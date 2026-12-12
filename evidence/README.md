# Minh chứng

Ảnh chụp console AWS, có Account ID và Region ở góc phải trên. Ảnh 01–02 ở tài khoản lab có hướng dẫn; các ảnh còn lại ở AWS Academy Learner Lab (account 378279369127, us-east-1). Email cá nhân trong ảnh SNS đã được làm mờ.

## Tuần 1

| Ảnh | Ngày | Nội dung |
|---|---|---|
| [01](week-1/01-voclabs-dnsfw-domain-list-denied.png) | 04/12 | Lab có hướng dẫn: tạo DNS Firewall domain list bị từ chối (not authorized) |
| [02](week-1/02-voclabs-query-logging-denied.png) | 04/12 | Lab có hướng dẫn: cấu hình Query logging bị từ chối |
| [03](week-1/03-learnerlab-dnsfw-domain-list-denied.png) | 05/12 | Learner Lab: tạo DNS Firewall domain list bị từ chối |
| [04](week-1/04-learnerlab-query-logging-denied.png) | 05/12 | Learner Lab: Query logging bị từ chối; dải xanh: tạo log group thành công |
| [05](week-1/05-s3-bucket-dnsfw-24110129-logs.png) | 11/12 | S3 bucket `dnsfw-24110129-logs` với `athena-results/`, `lists/`, `querylogs/` |
| [06](week-1/06-sg-dnsfw-sg.png) | 11/12 | Security group `dnsfw-sg`: DNS UDP/TCP 53 từ 172.31.0.0/16 |
| [07](week-1/07-dnsfw-domain-list-denied-1112.png) | 11/12 | Chụp lại: `route53resolver:CreateFirewallDomainList` bị từ chối |
| [08](week-1/08-query-logging-s3-denied-1112.png) | 11/12 | Query logging với đích S3 bị từ chối (`CreateResolverQueryLogConfig`) |
| [09](week-1/09-log-group-dnsfw-querylogs.png) | 11/12 | Log group `dnsfw-querylogs`, giữ 1 tuần |
| [10](week-1/10-sns-dnsfw-alerts-confirmed.png) | 11/12 | SNS topic `dnsfw-alerts`, subscription email Confirmed |
| [11](week-1/11-ssm-test-perm-cli-checks.png) | 11/12 | Session Manager trên EC2 `test-perm`: chạy bằng LabRole, ghi CloudWatch Logs và S3 |
| [12](week-1/12-log-stream-hello.png) | 11/12 | Log stream `test` có dòng `hello` do EC2 ghi |
| [13](week-1/13-ec2-test-perm-terminated.png) | 11/12 | EC2 `test-perm` được terminate sau khi kiểm tra |
