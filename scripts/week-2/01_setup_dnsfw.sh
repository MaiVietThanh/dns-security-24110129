#!/usr/bin/env bash
# Cài dns-fw trên EC2 Amazon Linux 2023 (chạy 1 lần, bằng root):
#   sudo bash 01_setup_dnsfw.sh
# Làm: cài gói, lấy cấu hình từ repo GitHub, đưa 5 file RPZ lên S3, nạp RPZ, bật Unbound và nginx.
set -euo pipefail
REPO=https://github.com/MaiVietThanh/dns-security-24110129.git
BUCKET=${BUCKET:-dnsfw-24110129-logs}   # CloudFormation truyen bucket rieng qua bien BUCKET
export AWS_DEFAULT_REGION=us-east-1

echo "== 1. Cai goi"
dnf install -y unbound bind-utils nginx git cronie >/dev/null
unbound -V | head -1

echo "== 2. Lay IP private va ma nguon"
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
echo "IP private cua dns-fw: $IP"
rm -rf /opt/dnsfw && git clone -q --depth 1 "$REPO" /opt/dnsfw
cd /opt/dnsfw && git log -1 --format='Commit dang dung: %h %s' && cd - >/dev/null

echo "== 3. Cau hinh Unbound"
[ -f /etc/unbound/unbound.conf.orig ] || cp -p /etc/unbound/unbound.conf /etc/unbound/unbound.conf.orig
sed "s/__DNSFW_IP__/$IP/g" /opt/dnsfw/config/unbound/dnsfw.conf > /etc/unbound/unbound.conf
install -d -o unbound -g unbound -m 755 /var/log/unbound /run/unbound
[ -s /var/lib/unbound/root.key ] || unbound-anchor -a /var/lib/unbound/root.key || true
chown unbound:unbound /var/lib/unbound/root.key

echo "== 4. Dua RPZ len S3 (lists/) roi tai ve qua sync_rpz.sh"
aws s3 cp /opt/dnsfw/config/unbound/rpz/ "s3://$BUCKET/lists/" --recursive \
  --exclude "*" --include "*.rpz" --only-show-errors
install -m 755 /opt/dnsfw/scripts/week-2/02_sync_rpz.sh /usr/local/bin/sync_rpz.sh
/usr/local/bin/sync_rpz.sh --no-reload

echo "== 5. Bat Unbound"
unbound-checkconf
# TC9 (31/12): mac dinh Restart=no, Unbound bi kill thi client mat DNS -> cho systemd tu chay lai sau 2 giay
mkdir -p /etc/systemd/system/unbound.service.d
printf '[Service]\nRestart=on-failure\nRestartSec=2\n' > /etc/systemd/system/unbound.service.d/restart.conf
systemctl daemon-reload
systemctl enable unbound
systemctl restart unbound
sleep 2
systemctl is-active unbound
ss -lnup | grep ':53 ' || true

echo "== 6. Trang chan nginx"
[ -f /etc/nginx/nginx.conf.orig ] || cp -p /etc/nginx/nginx.conf /etc/nginx/nginx.conf.orig
install -m 644 /opt/dnsfw/config/nginx/nginx.conf /etc/nginx/nginx.conf
install -d /usr/share/nginx/dnsfw
install -m 644 /opt/dnsfw/config/nginx/blocked.html /usr/share/nginx/dnsfw/blocked.html
nginx -t
systemctl enable --now nginx
systemctl restart nginx

echo "== XONG. IP dns-fw = $IP (ghi lai de cau hinh client)"
