#!/usr/bin/env bash
# Tạo metric filter + alarm + gửi email qua SNS (chạy trong CloudShell, hoặc trên dns-fw nếu LabRole đủ quyền):
#   bash 12_create_alarm.sh
# Metric DNSFW/BlockedQueries đếm dòng log "rpz: applied" của 3 zone chặn (blocklist, threat-feed, policy).
# Alarm: tổng >= 1 trong 1 phút -> gửi email đến topic dnsfw-alerts.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
LG=dnsfw-querylogs
PATTERN='?"[blocklist]" ?"[threat-feed]" ?"[policy]"'

echo "== 1. Thu pattern voi dong log that (phai khop 3 dong dau, khong khop 2 dong sau)"
aws logs test-metric-filter --filter-pattern "$PATTERN" --log-event-messages \
  "Dec 16 01:55:10 unbound[2690:0] info: rpz: applied [blocklist] example.net. rpz-nxdomain 172.31.23.153@41532 example.net. A IN" \
  "Dec 16 01:55:11 unbound[2690:0] info: rpz: applied [threat-feed] example.org. rpz-nodata 172.31.23.153@41533 example.org. A IN" \
  "Dec 16 01:55:12 unbound[2690:0] info: rpz: applied [policy] facebook.com. rpz-local-data 172.31.23.153@41534 facebook.com. A IN" \
  "Dec 16 01:55:13 unbound[2690:0] info: rpz: applied [allowlist] ssm.us-east-1.amazonaws.com. rpz-passthru 172.31.23.153@41535 ssm.us-east-1.amazonaws.com. A IN" \
  "Dec 16 01:55:14 unbound[2690:0] info: rpz: applied [watchlist] wikipedia.org. rpz-disabled 172.31.23.153@41536 wikipedia.org. A IN" \
  --query 'matches[].eventNumber' --output text

echo "== 2. Metric filter"
aws logs put-metric-filter --log-group-name "$LG" --filter-name dnsfw-blocked \
  --filter-pattern "$PATTERN" \
  --metric-transformations metricName=BlockedQueries,metricNamespace=DNSFW,metricValue=1,defaultValue=0
aws logs put-metric-filter --log-group-name "$LG" --filter-name dnsfw-watchlist \
  --filter-pattern '"[watchlist]"' \
  --metric-transformations metricName=AlertQueries,metricNamespace=DNSFW,metricValue=1,defaultValue=0

echo "== 3. Alarm -> SNS dnsfw-alerts"
TOPIC=$(aws sns list-topics --query "Topics[?ends_with(TopicArn, ':dnsfw-alerts')].TopicArn" --output text)
[ -n "$TOPIC" ] || { echo "LOI: khong thay SNS topic dnsfw-alerts"; exit 1; }
aws cloudwatch put-metric-alarm --alarm-name dnsfw-blocked-queries \
  --alarm-description "DNS firewall chan truy van (blocklist/threat-feed/policy)" \
  --namespace DNSFW --metric-name BlockedQueries --statistic Sum \
  --period 60 --evaluation-periods 1 --threshold 1 \
  --comparison-operator GreaterThanOrEqualToThreshold --treat-missing-data notBreaching \
  --alarm-actions "$TOPIC" --ok-actions "$TOPIC" \
  --tags Key=Project,Value=dns-security Key=Owner,Value=24110129
aws cloudwatch describe-alarms --alarm-names dnsfw-blocked-queries \
  --query 'MetricAlarms[].[AlarmName,StateValue,Threshold]' --output table
