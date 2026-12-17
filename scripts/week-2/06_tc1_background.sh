#!/usr/bin/env bash
# TC1: lưu lượng DNS nền bình thường trong 30 phút (chạy trên client, để làm mốc so sánh cho TC6 tuần 3).
#   nohup bash 06_tc1_background.sh 30 > tc1.log 2>&1 &
MINUTES=${1:-30}
DOMAINS="amazon.com aws.amazon.com google.com youtube.com github.com stackoverflow.com
wikipedia.org vnexpress.net tuoitre.vn hcmute.edu.vn microsoft.com apple.com cloudflare.com
ubuntu.com python.org pypi.org npmjs.com docker.com s3.amazonaws.com ec2.us-east-1.amazonaws.com"
END=$(( $(date +%s) + MINUTES*60 ))
echo "TC1 bat dau: $(date -u '+%F %T') UTC, $MINUTES phut"
n=0
while [ "$(date +%s)" -lt "$END" ]; do
  d=$(echo $DOMAINS | tr ' ' '\n' | shuf -n1)
  t=$(shuf -n1 -e A A A AAAA MX)
  dig +short "$d" "$t" >/dev/null
  n=$((n+1)); sleep "$(shuf -i 1-5 -n1)"
done
echo "TC1 ket thuc: $(date -u '+%F %T') UTC, $n truy van"
