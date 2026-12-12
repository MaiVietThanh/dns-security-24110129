# DNS Security: DNS Firewall và phân tích DNS query log trên AWS Learner Lab

Đồ án môn Điện toán đám mây, nhóm đề tài Security & Compliance, đợt 2.
GVHD: Huỳnh Xuân Phụng · Sinh viên: Mai Viết Thành (24110129) · Làm cá nhân.
Link github: https://github.com/MaiVietThanh/dns-security-24110129

Tên đề tài gốc: *DNS Security with Route 53 Resolver DNS Firewall and Query Log Analysis*.

## Tình trạng: hết tuần 1 (03/12 – 12/12/2026)

| Hạng mục | Trạng thái | Ở đâu |
|---|---|---|
| Kiểm tra quyền Route 53 Resolver DNS Firewall | Bị chặn trong Learner Lab (đã thử 05/12 và 11/12) | `evidence/week-1/03`, `07` |
| Kiểm tra quyền Resolver Query logging (cả đích S3) | Bị chặn trong Learner Lab | `evidence/week-1/04`, `08` |
| S3 bucket, security group, log group, SNS topic | Đã tạo, gắn tag `Project=dns-security`, `Owner=24110129` | `evidence/week-1/05`, `06`, `09`, `10` |
| EC2 thử quyền: Session Manager, LabRole ghi CloudWatch Logs và S3 | Đạt, EC2 đã terminate | `evidence/week-1/11`–`13` |
| Sơ đồ kiến trúc | Xong | `docs/architecture/` |
| Kế hoạch 4 tuần | Xong | `docs/plan-4-weeks.md` |
| Worklog tuần 1 | 13 giờ | `worklog/week-1.md` |
| Script, cấu hình Unbound RPZ, truy vấn Athena | Bản nháp, chạy thử ở tuần 2–3 | `scripts/`, `config/`, `sql/` |

## Vì sao không dùng Route 53 Resolver DNS Firewall

Trong AWS Academy Learner Lab (account 378279369127, region us-east-1), hai API sau bị từ chối với lỗi *not authorized*:

- `route53resolver:CreateFirewallDomainList` (DNS Firewall)
- `route53resolver:CreateResolverQueryLogConfig` (Query logging, kể cả khi đích là S3)

Đề bài cho phép ghi chú khi DNS Firewall không có trong Learner Lab. Vì vậy đồ án tự dựng DNS firewall trên EC2 bằng **Unbound với Response Policy Zone (RPZ)**, giữ cùng mục đích với DNS Firewall: cho phép, chặn, ghi đè và cảnh báo theo danh sách tên miền.

| Zone RPZ (theo thứ tự) | Hành động | Tương tự trong DNS Firewall |
|---|---|---|
| allowlist | `CNAME rpz-passthru.` cho qua | ALLOW |
| blocklist | `CNAME .` trả NXDOMAIN | BLOCK NXDOMAIN |
| threat-feed | `CNAME *.` trả NODATA | BLOCK NODATA |
| policy | trả IP trang chặn | BLOCK OVERRIDE |
| watchlist | `rpz-action-override: disabled` + ghi log | ALERT |

Log của Unbound được chuyển sang JSON với tên trường giống Route 53 Resolver query log, đẩy lên S3 theo phân vùng `dt=YYYY-MM-DD`, rồi phân tích bằng Athena. CloudWatch Logs + alarm + SNS dùng để cảnh báo.

## Kiến trúc

![Sơ đồ kiến trúc](docs/architecture/architecture.png)

Mã Mermaid của sơ đồ: [`docs/architecture/architecture.mmd`](docs/architecture/architecture.mmd).

## Cấu trúc repo

```
config/unbound/      cấu hình Unbound và file RPZ (bản nháp tuần 1)
docs/architecture/   sơ đồ kiến trúc (PNG + Mermaid)
docs/plan-4-weeks.md kế hoạch 4 tuần
docs/reports/        báo cáo sơ bộ và báo cáo tuần 1 (PDF)
evidence/week-1/     ảnh minh chứng tuần 1, mô tả trong evidence/README.md
scripts/week-1/      lệnh kiểm tra quyền đã chạy trên EC2, lệnh CLI tương đương tài nguyên đã tạo
sql/                 truy vấn Athena (bản nháp)
worklog/             worklog theo tuần
```

## Tài nguyên AWS tuần 1

| Tài nguyên | Tên | Ghi chú |
|---|---|---|
| S3 bucket | `dnsfw-24110129-logs` | thư mục `querylogs/`, `lists/`, `athena-results/` |
| Security group | `dnsfw-sg` | vào: UDP/TCP 53 từ 172.31.0.0/16 |
| Security group | `client-sg` | không mở cổng vào |
| CloudWatch log group | `dnsfw-querylogs` | giữ 1 tuần |
| SNS topic | `dnsfw-alerts` | 1 subscription email |

Tất cả tạo bằng console trong tuần 1. Từ tuần 2 sẽ chuyển sang CloudFormation (thư mục `cfn/`).

## Ràng buộc Learner Lab được tuân thủ

Chỉ dùng us-east-1, LabRole/LabInstanceProfile (không tạo IAM user/role), EC2 cỡ nhỏ, gắn tag Project/Owner, tắt hoặc xoá tài nguyên sau mỗi buổi. Không đưa khoá truy cập AWS hay file `.pem` vào repo.

## Sử dụng AI

Có dùng Claude (Anthropic) để giải thích khái niệm, hướng dẫn thao tác console, soạn báo cáo. Mọi tài nguyên được tạo và kiểm tra trực tiếp trên Learner Lab; ảnh minh chứng là ảnh chụp thật. Chi tiết từng ngày ghi ở cột "AI hỗ trợ" trong `worklog/`.
