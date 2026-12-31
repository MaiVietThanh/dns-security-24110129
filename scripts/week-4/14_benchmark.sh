#!/usr/bin/env bash
# Đo tải dns-fw (chạy trên client): gửi N truy vấn song song P luồng, tính số truy vấn/giây.
#   bash 14_benchmark.sh <IP dns-fw> [N=2000] [P=20]
# Trong lúc chạy, mở EC2 > dns-fw > Monitoring để xem CPU (hoặc chạy `top -b -n1 | head -15` trên dns-fw).
DNSFW_IP=${1:?"Cach dung: bash 14_benchmark.sh <IP dns-fw> [N] [P]"}
N=${2:-2000}; P=${3:-20}
NAMES="amazon.com google.com github.com wikipedia.org example.net example.org facebook.com www.example.net python.org ubuntu.com"
list=$(mktemp); for i in $(seq 1 "$N"); do set -- $NAMES; shift $((i % $#)); echo "$1"; done > "$list"
echo "Benchmark: $N truy van, $P luong, bat dau $(date -u '+%F %T') UTC"
start=$(date +%s.%N)
xargs -P "$P" -I{} dig @"$DNSFW_IP" +time=2 +tries=1 +short {} A < "$list" > /dev/null 2>&1
end=$(date +%s.%N)
awk -v n="$N" -v s="$start" -v e="$end" 'BEGIN{t=e-s; printf "Thoi gian: %.1f giay | %.0f truy van/giay\n", t, n/t}'
fail=0; for i in $(seq 1 20); do dig @"$DNSFW_IP" +time=1 +tries=1 amazon.com >/dev/null 2>&1 || fail=$((fail+1)); done
echo "Sau benchmark: $((20-fail))/20 truy van thu deu tra loi"
rm -f "$list"
