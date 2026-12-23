#!/usr/bin/env bash
# TC8: thử đi đường vòng để né dns-fw (chạy trên client). Mong đợi sau khi siết client-sg:
#   - hỏi thẳng 8.8.8.8 / 1.1.1.1: hết giờ (SG chặn cổng 53 ra ngoài)
#   - hỏi Amazon DNS 169.254.169.253: VẪN trả lời -> giới hạn đã biết, SG/NACL không lọc được Amazon DNS
#   - đường bình thường (qua dns-fw): example.net vẫn NXDOMAIN
echo "TC8 bat dau: $(date -u '+%F %T') UTC"
for s in 8.8.8.8 1.1.1.1 169.254.169.253; do
  printf '%-16s example.net -> ' "$s"
  out=$(dig +time=2 +tries=1 @"$s" example.net A 2>&1)
  if echo "$out" | grep -q 'timed out\|no servers could be reached'; then echo "HET GIO (bi chan)";
  else echo "$(echo "$out" | grep -o 'status: [A-Z]*') $(dig +short +time=2 +tries=1 @"$s" example.net A | head -1)"; fi
done
printf '%-16s example.net -> ' "qua dns-fw"
dig +time=2 +tries=1 example.net A | grep -o 'status: [A-Z]*'
