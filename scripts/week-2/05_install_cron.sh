#!/usr/bin/env bash
# Cài ship_logs.py và cron trên dns-fw (chạy bằng root):  sudo bash 05_install_cron.sh
#  - 5 phút/lần: đẩy phần log mới lên S3
#  - 30 phút/lần: tải lại RPZ từ S3 (sửa danh sách trên S3 là dns-fw tự cập nhật)
set -euo pipefail
cd /opt/dnsfw && git pull -q && git log -1 --format='Commit dang dung: %h %s'
install -m 755 /opt/dnsfw/scripts/week-2/ship_logs.py /usr/local/bin/ship_logs.py
install -m 755 /opt/dnsfw/scripts/week-2/02_sync_rpz.sh /usr/local/bin/sync_rpz.sh
cat > /etc/cron.d/dnsfw <<'CRON'
PATH=/usr/local/bin:/usr/bin:/bin
*/5 * * * * root /usr/local/bin/ship_logs.py >> /var/log/dnsfw-ship.log 2>&1
*/30 * * * * root /usr/local/bin/sync_rpz.sh >> /var/log/dnsfw-sync.log 2>&1
CRON
systemctl enable --now crond
cat /etc/cron.d/dnsfw
