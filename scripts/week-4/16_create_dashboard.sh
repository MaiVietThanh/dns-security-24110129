#!/usr/bin/env bash
# Tạo CloudWatch dashboard "dnsfw-dashboard" để demo (chạy trong CloudShell):
#   bash 16_create_dashboard.sh
# Gồm: biểu đồ truy vấn bị chặn / cảnh báo theo phút, trạng thái alarm, số lần chặn theo zone, 20 dòng log mới nhất.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
LG=dnsfw-querylogs
ALARM_ARN=$(aws cloudwatch describe-alarms --alarm-names dnsfw-blocked-queries --query 'MetricAlarms[0].AlarmArn' --output text)
cat > /tmp/dash.json <<JSON
{"widgets":[
 {"type":"metric","x":0,"y":0,"width":12,"height":6,"properties":{"title":"Truy van bi chan / canh bao (moi phut)","region":"us-east-1","view":"timeSeries","stat":"Sum","period":60,
  "metrics":[["DNSFW","BlockedQueries",{"label":"Bi chan (blocklist, threat-feed, policy)"}],["DNSFW","AlertQueries",{"label":"Canh bao (watchlist)"}]]}},
 {"type":"alarm","x":12,"y":0,"width":12,"height":6,"properties":{"title":"Trang thai alarm","alarms":["$ALARM_ARN"]}},
 {"type":"log","x":0,"y":6,"width":12,"height":6,"properties":{"title":"So lan ap dung theo zone (RPZ)","region":"us-east-1","view":"bar",
  "query":"SOURCE '$LG' | filter @message like /rpz: applied/ | parse @message 'rpz: applied [*]' as zone | stats count(*) as so_lan by zone"}},
 {"type":"log","x":12,"y":6,"width":12,"height":6,"properties":{"title":"20 dong log rpz moi nhat","region":"us-east-1","view":"table",
  "query":"SOURCE '$LG' | fields @timestamp, @message | filter @message like /rpz: applied/ | sort @timestamp desc | limit 20"}}
]}
JSON
aws cloudwatch put-dashboard --dashboard-name dnsfw-dashboard --dashboard-body file:///tmp/dash.json
echo "Mo: https://us-east-1.console.aws.amazon.com/cloudwatch/home?region=us-east-1#dashboards/dashboard/dnsfw-dashboard"
