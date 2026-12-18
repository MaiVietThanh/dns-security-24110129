# Worklog tuần 2 (12/12 – 18/12/2026)

Sinh viên: Mai Viết Thành · MSSV 24110129 · Làm cá nhân (vai trò: toàn bộ)
Môi trường: AWS Academy Learner Lab, account 378279369127, us-east-1, VPC vpc-0e5911969f4e2ce36.
Giờ ghi theo giờ Việt Nam (UTC+7), dựa trên thời điểm commit.

| Ngày | Công việc | Giờ | AI hỗ trợ | Commit | Minh chứng |
|---|---|---|---|---|---|
| 13–14/12 | Đọc hướng dẫn tuần 2, tìm hiểu cú pháp RPZ của Unbound, chuẩn bị 5 file RPZ | 3 | Giải thích RPZ, soạn hướng dẫn từng bước | – | – |
| 15/12 | Buổi 1: mở cổng 80 cho `dnsfw-sg`, tạo EC2 `dns-fw`, cài Unbound 1.17.1 + nginx bằng `01_setup_dnsfw.sh`, sửa lỗi cấu hình và DNSSEC | 1,5 | Viết script, đọc log lỗi, đề xuất cách sửa | 873412f, 44ccc56, 17365da, 876ba42, 61f58fb, 802831f | `evidence/week-2/01`–`04` |
| 16/12 | Buổi 2: tạo EC2 `client`, trỏ DNS về dns-fw, chạy TC2–TC5, cập nhật blocklist từ S3 | 1 | Viết script client và test case | 3e951e2, f33c1e9, 460bc2d | `evidence/week-2/05`–`11` |
| 17/12 | Buổi 3: `ship_logs.py` chuyển log Unbound sang JSON (tên trường giống Route 53 query log), đẩy lên S3 theo `dt=`, cron 5 phút | 1,5 | Viết `ship_logs.py`, giải thích lệnh | 4670b72, cff99e1 | `evidence/week-2/12`–`15`, `docs/log-samples.txt` |
| 17/12 | Buổi 4: TC1 lưu lượng nền 30 phút; Athena: tạo database, bảng có partition projection, chạy truy vấn 01–03 | 1 | Viết SQL, hướng dẫn console Athena | a0958c9, (commit buổi 4) | `evidence/week-2/16`–`19`, `sql/` |
| 18/12 | Viết worklog, nội dung báo cáo tuần 2 | 1 | Soạn nháp báo cáo | (commit buổi 4) | `worklog/week-2.md` |
| **Tổng** | | **9 giờ** | | | |

## Kết quả kiểm thử

| TC | Nội dung | Kết quả |
|---|---|---|
| TC0 | `amazon.com` qua dns-fw | Đạt: NOERROR, có IP |
| TC1 | Lưu lượng nền 30 phút trên client | Đạt: 593 truy vấn (13:25–13:55 UTC 17/12), có trong Athena |
| TC2 | Blocklist `example.net`, `a.example.net` | Đạt: NXDOMAIN; allowlist `www.example.net` vẫn có IP |
| TC3 | Threat-feed `example.org` | Đạt: NOERROR không bản ghi (NODATA) |
| TC4 | Policy `facebook.com` | Đạt: trả IP dns-fw 172.31.25.34, HTTP ra trang chặn |
| TC5 | Watchlist `wikipedia.org` | Đạt: vẫn phân giải, log ghi `rpz-disabled` (ALERT) |
| – | Cập nhật blocklist từ S3 | Đạt: thêm `neverssl.com`, sau `sync_rpz.sh` thành NXDOMAIN |
| – | Log lên S3 + Athena | Đạt: `dt=2026-12-15/16/17`, truy vấn 02 thấy đủ 5 zone, quét 6.69 KB |

## Ghi chú

- Trong log JSON, zone policy (`facebook.com`, chuyển hướng về trang chặn) ghi `firewall_rule_action = BLOCK`. Theo Route 53 DNS Firewall, OVERRIDE là kiểu phản hồi của hành động BLOCK (như NXDOMAIN, NODATA), nên giữ `BLOCK`; kiểu phản hồi nằm ở cột `rpz_action` (`nxdomain`, `nodata`, `local-data`).
- Dòng có `srcaddr = 127.0.0.1` là lệnh `dig` thử ngay trên dns-fw ở buổi 1.
- Chi phí: 2 EC2 t3.micro chạy theo buổi rồi stop; S3 và Athena chỉ vài KB dữ liệu.

## Kế hoạch tuần 3 (19/12 – 25/12)

CloudFormation cho tài nguyên nền, TC6 mô phỏng truy vấn độc hại (tên miền ngẫu nhiên kiểu DGA, subdomain dài kiểu tunneling) và chạy `sql/04`, `sql/05`, cảnh báo CloudWatch alarm + SNS, threat feed tự cập nhật từ URLhaus.
