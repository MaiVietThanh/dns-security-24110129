#!/usr/bin/env bash
# Cài phần tuần 3 lên dns-fw (chạy bằng root):  sudo bash 08_install_week3.sh
#  - script cập nhật threat feed + cron 1 lần/ngày (02:00 UTC)
#  - đưa danh sách bổ sung threat-extra.txt lên S3 (chỉ khi S3 chưa có)
set -euo pipefail
BUCKET=${BUCKET:-dnsfw-24110129-logs}   # CloudFormation truyen bucket rieng qua bien BUCKET
export AWS_DEFAULT_REGION=us-east-1
cd /opt/dnsfw && git pull -q && git log -1 --format='Commit dang dung: %h %s'
install -m 755 scripts/week-3/gen_threat_feed.py /usr/local/bin/gen_threat_feed.py
install -m 755 scripts/week-3/07_update_threat_feed.sh /usr/local/bin/update_threat_feed.sh
install -m 755 scripts/week-2/02_sync_rpz.sh /usr/local/bin/sync_rpz.sh
install -m 755 scripts/week-2/ship_logs.py /usr/local/bin/ship_logs.py
aws s3 ls "s3://$BUCKET/lists/threat-extra.txt" >/dev/null 2>&1 || \
  aws s3 cp config/unbound/lists/threat-extra.txt "s3://$BUCKET/lists/threat-extra.txt" --only-show-errors
cat > /etc/cron.d/dnsfw <<CRON
PATH=/usr/local/bin:/usr/bin:/bin
BUCKET=$BUCKET
*/5 * * * * root /usr/local/bin/ship_logs.py >> /var/log/dnsfw-ship.log 2>&1
*/30 * * * * root /usr/local/bin/sync_rpz.sh >> /var/log/dnsfw-sync.log 2>&1
0 2 * * * root /usr/local/bin/update_threat_feed.sh >> /var/log/dnsfw-threat.log 2>&1
CRON
cat /etc/cron.d/dnsfw
