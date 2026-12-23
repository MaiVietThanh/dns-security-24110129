#!/usr/bin/env bash
# Cài CloudWatch agent trên dns-fw, gửi unbound.log lên log group dnsfw-querylogs (chạy bằng root):
#   sudo bash 11_setup_cwagent.sh
# Quyền ghi CloudWatch Logs lấy từ LabRole (đã thử ở tuần 1).
set -euo pipefail
cd /opt/dnsfw && git pull -q && git log -1 --format='Commit dang dung: %h %s'
dnf install -y amazon-cloudwatch-agent >/dev/null
install -m 644 config/cloudwatch/amazon-cloudwatch-agent.json \
  /opt/aws/amazon-cloudwatch-agent/etc/dnsfw.json
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/dnsfw.json
sleep 3
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
