-- Tuần 2: tạo database và bảng (chạy trong Athena, us-east-1). Đã chạy 17/12/2026, xem evidence/week-2/16.
CREATE DATABASE IF NOT EXISTS dnslogs;

CREATE EXTERNAL TABLE dnslogs.query_logs (
  version string, account_id string, region string, vpc_id string,
  query_timestamp string, query_name string, query_type string, query_class string,
  rcode string, srcaddr string, srcport string, transport string,
  firewall_rule_action string, firewall_domain_list_id string,
  event string, rpz_action string, source string
)
PARTITIONED BY (dt string)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
LOCATION 's3://dnsfw-24110129-logs/querylogs/'
TBLPROPERTIES (
  'projection.enabled'='true', 'projection.dt.type'='date',
  'projection.dt.format'='yyyy-MM-dd', 'projection.dt.range'='2026-12-01,NOW',
  'storage.location.template'='s3://dnsfw-24110129-logs/querylogs/dt=${dt}/'
);
