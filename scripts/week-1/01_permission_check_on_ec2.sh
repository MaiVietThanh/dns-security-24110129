#!/usr/bin/env bash
# Tuần 1 (11/12/2026): kiểm tra quyền của LabInstanceProfile (LabRole) từ EC2 thử "test-perm".
# Chạy trong Session Manager trên EC2 Amazon Linux 2023, us-east-1.
# Kết quả thực tế: evidence/week-1/11-ssm-test-perm-cli-checks.png, 12-log-stream-hello.png
set -euo pipefail
REGION=us-east-1
BUCKET=dnsfw-24110129-logs
LOG_GROUP=dnsfw-querylogs

# 1. Máy đang chạy bằng role nào (mong đợi: assumed-role/LabRole/<instance-id>)
aws sts get-caller-identity

# 2. Ghi log vào CloudWatch Logs (quyền CloudWatch agent sẽ cần)
aws logs create-log-stream --log-group-name "$LOG_GROUP" --log-stream-name test --region "$REGION"
aws logs put-log-events --log-group-name "$LOG_GROUP" --log-stream-name test \
  --log-events timestamp=$(date +%s000),message=hello --region "$REGION"

# 3. Ghi file vào S3 (quyền ship_logs.py sẽ cần)
# Lưu ý: Session Manager mở shell ở "/", ssm-user không ghi được file ở đó -> cd ~ trước.
cd ~
echo hi > t.txt
aws s3 cp t.txt "s3://$BUCKET/querylogs/t.txt"
aws s3 ls "s3://$BUCKET/querylogs/"

# Dọn dẹp: xóa file thử để Athena không đọc nhầm
aws s3 rm "s3://$BUCKET/querylogs/t.txt"
