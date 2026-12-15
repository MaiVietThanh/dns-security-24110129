#!/usr/bin/env bash
# Tải 5 file RPZ từ S3 (lists/) về /etc/unbound/rpz/, kiểm tra rồi mới nạp vào Unbound.
# Chạy trên EC2 dns-fw bằng root:  sudo /usr/local/bin/sync_rpz.sh   (thêm --no-reload khi cài lần đầu)
# Lý do phải kiểm tra trước: thử ngày 13/12, một file RPZ sai cú pháp làm Unbound dừng hẳn khi reload
# ("fatal error: auth_zones could not be setup"), tức là mọi client mất DNS.
set -euo pipefail
BUCKET=${BUCKET:-dnsfw-24110129-logs}
DST=/etc/unbound/rpz
ZONES="allowlist blocklist threat-feed policy watchlist"
export AWS_DEFAULT_REGION=us-east-1

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
aws s3 cp "s3://$BUCKET/lists/" "$TMP/" --recursive --exclude "*" --include "*.rpz" --only-show-errors

# IP private của máy này (IMDSv2) để điền vào policy.rpz
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
sed -i "s/__DNSFW_IP__/$IP/g" "$TMP/policy.rpz"

# 1) Đủ 5 file
for z in $ZONES; do
  [ -s "$TMP/$z.rpz" ] || { echo "LOI: thieu $z.rpz tren S3, giu ban cu"; exit 1; }
done

# 2) Nạp thử bằng một Unbound tạm (cổng 5399). Zone sai thì nó thoát ngay,
#    zone đúng thì nó chạy đến khi timeout dừng (mã 124).
{
  echo 'server:'
  echo '  interface: 127.0.0.1'
  echo '  port: 5399'
  echo '  username: ""'
  echo '  chroot: ""'
  echo "  directory: \"$TMP\""
  echo '  pidfile: ""'
  echo '  use-syslog: no'
  echo "  logfile: \"$TMP/check.log\""
  echo '  module-config: "respip iterator"'
  for z in $ZONES; do
    echo 'rpz:'
    echo "  name: $z.rpz.local."
    echo "  zonefile: $TMP/$z.rpz"
  done
} > "$TMP/check.conf"
rc=0; timeout 3 unbound -d -c "$TMP/check.conf" >/dev/null 2>&1 || rc=$?
if [ "$rc" -ne 124 ]; then
  echo "LOI: file RPZ moi khong nap duoc, giu ban cu. Chi tiet:"; grep -i error "$TMP/check.log" || true
  exit 1
fi

# 3) Thay file và nạp lại
install -d -m 755 "$DST"
for z in $ZONES; do install -m 644 "$TMP/$z.rpz" "$DST/$z.rpz"; done
if [ "${1:-}" = "--no-reload" ]; then echo "Da chep RPZ (chua reload)"; exit 0; fi
unbound-checkconf >/dev/null
unbound-control reload
echo "Da nap RPZ moi luc $(date '+%F %T')"
unbound-control list_auth_zones
