#!/usr/bin/env bash
# TC6: mô phỏng truy vấn độc hại từ client (chạy trên client, KHÔNG gửi dữ liệu thật ra ngoài):
#   bash 09_tc6_tunneling.sh tunnel   # 300 truy vấn TXT, subdomain ngẫu nhiên dài, giống DNS tunneling
#   bash 09_tc6_tunneling.sh dga      # 100 tên miền ngẫu nhiên kiểu DGA (malware tự sinh tên), phần lớn NXDOMAIN
# Tên miền đích là example.com (miền dành riêng cho thử nghiệm, RFC 2606) nên không chạm hạ tầng của ai.
# Ghi lại giờ bắt đầu/kết thúc để lọc trong Athena (sql/04, sql/05).
set -uo pipefail
MODE=${1:-tunnel}
rnd() { tr -dc 'a-z0-9' </dev/urandom | head -c "$1"; }
echo "TC6 ($MODE) bat dau: $(date -u '+%F %T') UTC"
n=0
case "$MODE" in
  tunnel)
    # Mỗi truy vấn: <40 ký tự ngẫu nhiên>.<số thứ tự>.tunnel-demo.example.com (dài > 50 ký tự)
    for i in $(seq 1 300); do
      dig +short +time=1 +tries=1 "$(rnd 40).$i.tunnel-demo.example.com" TXT >/dev/null
      n=$((n+1)); sleep 0.$((RANDOM % 5 + 1))
    done ;;
  dga)
    for i in $(seq 1 100); do
      dig +short +time=1 +tries=1 "$(rnd 12)$(rnd 4).com" A >/dev/null
      n=$((n+1)); sleep 0.$((RANDOM % 5 + 1))
    done ;;
  *) echo "Cach dung: $0 tunnel|dga"; exit 1 ;;
esac
echo "TC6 ($MODE) ket thuc: $(date -u '+%F %T') UTC, $n truy van"
