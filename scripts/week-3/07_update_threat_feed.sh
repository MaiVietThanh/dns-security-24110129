#!/usr/bin/env bash
# Tự động cập nhật zone threat-feed từ URLhaus + danh sách bổ sung trên S3 (chạy trên dns-fw bằng root):
#   sudo /usr/local/bin/update_threat_feed.sh
# Các bước: tải nguồn -> sinh threat-feed.rpz -> lưu bản cũ trên S3 -> đưa bản mới lên S3
#           -> sync_rpz.sh kiểm tra bằng Unbound tạm rồi mới reload. Lỗi thì trả lại bản cũ.
set -euo pipefail
BUCKET=${BUCKET:-dnsfw-24110129-logs}
URL=${URLHAUS_URL:-https://urlhaus.abuse.ch/downloads/hostfile/}
export AWS_DEFAULT_REGION=us-east-1
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
STAMP=$(date -u +%Y%m%dT%H%M%SZ)

echo "== $(date -u '+%F %T') UTC: cap nhat threat-feed"
# 1) URLhaus. Nếu abuse.ch yêu cầu Auth-Key thì đặt biến URLHAUS_AUTH_KEY (đăng ký miễn phí).
HDR=(); [ -n "${URLHAUS_AUTH_KEY:-}" ] && HDR=(-H "Auth-Key: $URLHAUS_AUTH_KEY")
if curl -fsS --max-time 60 "${HDR[@]}" -o "$TMP/urlhaus.txt" "$URL"; then
  echo "Tai URLhaus OK: $(grep -vc '^#' "$TMP/urlhaus.txt" || true) dong"
else
  echo "CANH BAO: khong tai duoc URLhaus, chi dung danh sach bo sung"; : > "$TMP/urlhaus.txt"
fi
# 2) Danh sách bổ sung và allowlist trên S3
aws s3 cp "s3://$BUCKET/lists/threat-extra.txt" "$TMP/extra.txt" --only-show-errors || : > "$TMP/extra.txt"
aws s3 cp "s3://$BUCKET/lists/allowlist.rpz" "$TMP/allowlist.rpz" --only-show-errors
# 3) Sinh file mới
python3 /usr/local/bin/gen_threat_feed.py --hostfile "$TMP/urlhaus.txt" --extra "$TMP/extra.txt" \
  --allow "$TMP/allowlist.rpz" --out "$TMP/threat-feed.rpz"
# 4) Lưu bản cũ, đưa bản mới lên, nạp bằng sync_rpz.sh (có bước kiểm tra)
aws s3 cp "s3://$BUCKET/lists/threat-feed.rpz" "s3://$BUCKET/lists-archive/threat-feed-$STAMP.rpz" --only-show-errors || true
aws s3 cp "$TMP/threat-feed.rpz" "s3://$BUCKET/lists/threat-feed.rpz" --only-show-errors
if /usr/local/bin/sync_rpz.sh; then
  echo "== XONG: threat-feed co $(grep -c 'CNAME \*\.' /etc/unbound/rpz/threat-feed.rpz) ten mien"
else
  echo "LOI: ban moi khong nap duoc, tra lai ban cu tren S3"
  aws s3 cp "s3://$BUCKET/lists-archive/threat-feed-$STAMP.rpz" "s3://$BUCKET/lists/threat-feed.rpz" --only-show-errors || true
  exit 1
fi
