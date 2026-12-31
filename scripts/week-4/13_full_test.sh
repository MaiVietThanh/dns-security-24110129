#!/usr/bin/env bash
# Kiểm thử tổng thể (chạy trên client): đo tỉ lệ chặn đúng / chặn nhầm và độ trễ.
#   bash 13_full_test.sh <IP private cua dns-fw>
# - Danh sách "nên chặn": các tên miền demo của từng zone + tên miền độc hại thật trong threat feed.
# - Danh sách "không được chặn": tên miền phổ biến + dịch vụ AWS (allowlist).
# Bị chặn = NXDOMAIN, hoặc NOERROR mà không có bản ghi (NODATA), hoặc trả IP của dns-fw (trang chặn).
DNSFW_IP=${1:?"Cach dung: bash 13_full_test.sh <IP private cua dns-fw>"}
SHOULD_BLOCK="example.net a.example.net b.c.example.net example.org www.example.com facebook.com www.facebook.com 123.ywxww.net"
SHOULD_PASS="amazon.com google.com github.com microsoft.com cloudflare.com python.org ubuntu.com wikipedia.org www.example.net ssm.us-east-1.amazonaws.com s3.amazonaws.com"

check() {  # in ra: BLOCK hoac PASS
  local out st ans
  out=$(dig @"$DNSFW_IP" +time=2 +tries=1 "$1" A +noall +comments +answer)
  st=$(echo "$out" | grep -o 'status: [A-Z]*' | cut -d' ' -f2)
  ans=$(echo "$out" | grep -E '\sIN\s+A\s' | awk '{print $NF}' | head -1)
  if [ "$st" = NXDOMAIN ] || { [ "$st" = NOERROR ] && [ -z "$ans" ]; } || [ "$ans" = "$DNSFW_IP" ]; then
    echo "BLOCK $st ${ans:--}"; else echo "PASS $st ${ans:--}"; fi
}
echo "Kiem thu tong the: $(date -u '+%F %T') UTC | client $(hostname -I | awk '{print $1}') | dns-fw $DNSFW_IP"
tp=0; fn=0; tn=0; fp=0
echo; echo "== Nen chan"
for d in $SHOULD_BLOCK; do r=$(check "$d"); printf '%-30s %s\n' "$d" "$r"
  case $r in BLOCK*) tp=$((tp+1));; *) fn=$((fn+1));; esac; done
echo; echo "== Khong duoc chan"
for d in $SHOULD_PASS; do r=$(check "$d"); printf '%-30s %s\n' "$d" "$r"
  case $r in PASS*) tn=$((tn+1));; *) fp=$((fp+1));; esac; done
echo
echo "Chan dung : $tp/$((tp+fn))   (bo sot: $fn)"
echo "Chan nham : $fp/$((tn+fp))   (cho qua dung: $tn)"

echo; echo "== Do tre (trung binh 20 lan, ms) - lan dau chua co cache, cac lan sau co cache"
avg() { local s=0 t; for i in $(seq 1 20); do t=$(dig @"$1" +time=2 +tries=1 "$2" | awk '/Query time/{print $4}'); s=$((s+${t:-0})); done; echo $((s/20)); }
for d in amazon.com wikipedia.org; do
  printf '%-16s qua dns-fw: %4s ms | Amazon DNS truc tiep: %4s ms\n' "$d" "$(avg "$DNSFW_IP" "$d")" "$(avg 169.254.169.253 "$d")"
done
u="$(tr -dc a-z </dev/urandom | head -c 10).example.com"
printf 'Ten moi chua cache (%s) qua dns-fw: %s ms\n' "$u" "$(dig @"$DNSFW_IP" "$u" | awk '/Query time/{print $4}')"
echo "Xong: $(date -u '+%F %T') UTC"
