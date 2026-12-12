#!/usr/bin/env bash
# Tuần 1: các tài nguyên nền ĐÃ ĐƯỢC TẠO BẰNG CONSOLE ngày 11/12/2026 (xem evidence/week-1/).
# Script này ghi lại cấu hình tương đương bằng AWS CLI để tái tạo khi cần
# (tuần 3 sẽ chuyển sang CloudFormation trong thư mục cfn/). Chạy trong CloudShell, us-east-1.
set -euo pipefail
REGION=us-east-1
BUCKET=dnsfw-24110129-logs
TAGS_S3='TagSet=[{Key=Project,Value=dns-security},{Key=Owner,Value=24110129}]'
TAGS='Key=Project,Value=dns-security Key=Owner,Value=24110129'
VPC_ID=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text --region $REGION)

# S3 bucket + 3 thư mục (mặc định đã chặn public access, mã hóa SSE-S3)
aws s3api create-bucket --bucket $BUCKET --region $REGION
aws s3api put-bucket-tagging --bucket $BUCKET --tagging "$TAGS_S3"
for p in querylogs/ lists/ athena-results/; do aws s3api put-object --bucket $BUCKET --key $p; done

# Security group cho dns-fw: DNS UDP/TCP 53 chỉ từ VPC (tên SG không được bắt đầu bằng "sg-")
SG_FW=$(aws ec2 create-security-group --group-name dnsfw-sg --description "DNS 53 from VPC for dns-fw" \
  --vpc-id $VPC_ID --region $REGION --query GroupId --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_FW --region $REGION \
  --ip-permissions IpProtocol=udp,FromPort=53,ToPort=53,IpRanges=[{CidrIp=172.31.0.0/16}] \
                   IpProtocol=tcp,FromPort=53,ToPort=53,IpRanges=[{CidrIp=172.31.0.0/16}]
aws ec2 create-tags --resources $SG_FW --tags $TAGS --region $REGION

# Security group cho client: không có inbound
SG_CL=$(aws ec2 create-security-group --group-name client-sg --description "client, no inbound" \
  --vpc-id $VPC_ID --region $REGION --query GroupId --output text)
aws ec2 create-tags --resources $SG_CL --tags $TAGS --region $REGION

# CloudWatch log group, giữ log 1 tuần
aws logs create-log-group --log-group-name dnsfw-querylogs --tags Project=dns-security,Owner=24110129 --region $REGION
aws logs put-retention-policy --log-group-name dnsfw-querylogs --retention-in-days 7 --region $REGION

# SNS topic cảnh báo (đăng ký email làm trên console, cần bấm Confirm trong mail)
aws sns create-topic --name dnsfw-alerts --tags Key=Project,Value=dns-security Key=Owner,Value=24110129 --region $REGION
