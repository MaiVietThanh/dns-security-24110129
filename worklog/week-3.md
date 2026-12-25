# Worklog tuần 3 (19/12 – 25/12/2026)

Sinh viên: Mai Viết Thành · MSSV 24110129 · Làm cá nhân (vai trò: toàn bộ)
Môi trường: AWS Academy Learner Lab, account 378279369127, us-east-1, VPC vpc-0e5911969f4e2ce36.
Giờ ghi theo giờ Việt Nam (UTC+7), dựa trên thời điểm commit. Giờ các buổi là ước lượng từ lúc bắt đầu tới commit cuối buổi.

| Ngày | Công việc | Giờ | AI hỗ trợ | Commit | Minh chứng |
|---|---|---|---|---|---|
| 19–20/12 | Đọc yêu cầu tuần 3 của giảng viên, tìm hiểu CloudFormation, CloudWatch agent, dấu hiệu DGA/tunneling, chuẩn bị gói script tuần 3 | 3 | Giải thích khái niệm, soạn script và hướng dẫn từng bước | – | – |
| 21/12 | Buổi 1: threat feed tự động từ dữ liệu URLhaus (kiểm tra bằng Unbound tạm trước khi nạp, lưu bản cũ lên S3, cron 02:00 UTC); TC3 với tên miền độc hại thật; TC7 cập nhật danh sách từ S3 | 1 | Viết script, đọc lỗi 410, đề xuất nguồn thay thế | de5bbd8, bc6ab49, 049a8c1 | `evidence/week-3/01`–`05` |
| 22/12 | Buổi 2: TC6 mô phỏng DNS tunneling (300 truy vấn TXT subdomain dài) và DGA (100 tên miền ngẫu nhiên); Athena `sql/04`, `sql/05`, so với TC1 ngày 17/12 | 1 | Viết script TC6, viết và sửa SQL | 4389626, 1591d3a | `evidence/week-3/06`–`11` |
| 23/12 | Buổi 3: CloudWatch agent đẩy log Unbound lên `dnsfw-querylogs`; metric filter + alarm + SNS email; rà soát bảo mật (S3 chặn public + mã hoá, SG, git grep); TC8 thử vượt firewall và siết outbound `client-sg` | 1 | Viết script agent/alarm/TC8, hướng dẫn console | 6d95089, 7237faa | `evidence/week-3/12`–`22` |
| 24/12 | Buổi 4: CloudFormation `cfn/stack.yaml` dựng lại S3, SG, EC2 dns-fw + client, SNS, alarm; chạy lại test case trên hệ thống mới; làm rỗng bucket và xoá stack | 1 | Viết template, sửa `01_setup_dnsfw.sh` nhận biến BUCKET | 068ed95, 0861055 | `evidence/week-3/23`–`27b` |
| 24–25/12 | Viết worklog, nội dung báo cáo tuần 3 | 1 | Soạn nháp báo cáo | (commit worklog) | `worklog/week-3.md` |
| **Tổng** | | **8 giờ** | | | |

## Kết quả kiểm thử

| TC | Nội dung | Kết quả |
|---|---|---|
| Threat feed | Tải dữ liệu URLhaus, sinh `threat-feed.rpz`, nạp thử trước | Đạt: 675 tên miền (bỏ 1 tên nằm trong allowlist `*.amazonaws.com`), bản cũ lưu ở `lists-archive/` trên S3 |
| TC3 | Tên miền độc hại thật trong feed (`123.ywxww.net`) | Đạt: NOERROR, ANSWER 0 (NODATA); log `rpz: applied [threat-feed] ... rpz-nodata` |
| TC7 | Thêm `www.example.com` vào `threat-extra.txt` trên S3 | Đạt: trước có IP, sau khi cập nhật thành NODATA (676 tên miền) |
| TC6 tunneling | 300 truy vấn TXT, subdomain dài, 06:45:56–06:47:32 UTC 22/12 | Đạt: `sql/05` báo 1 dòng (cửa sổ 10 phút 06:40, `example.com`, 300 subdomain khác nhau, độ dài TB 68,6) |
| TC6 DGA | 100 tên miền ngẫu nhiên, 06:48:10–06:48:41 UTC | Đạt: `sql/04` ngày 22/12: 428 truy vấn, NXDOMAIN 100 (23,4%), TXT 300 (70,1%) |
| So với TC1 | Lưu lượng nền 17/12 | Đạt: `sql/04` 17/12: 727 truy vấn, NXDOMAIN 1,1%, TXT 0; `sql/05` với dt=17/12 trả 0 dòng (không báo nhầm) |
| Alarm | Truy vấn bị chặn ≥ 1 trong 60 giây | Đạt: email ALARM 12:44:10 UTC 23/12 (datapoint 3,0), sau đó email OK |
| Bảo mật | S3, SG, bí mật trong repo | Đạt: bucket chặn public + SSE-S3; `dnsfw-sg` chỉ mở 53/80 cho 172.31.0.0/16; git grep không thấy khoá/mật khẩu |
| TC8 | Client hỏi thẳng DNS khác để né firewall | Trước khi siết: 8.8.8.8, 1.1.1.1, 169.254.169.253 đều trả IP. Sau khi chỉ cho outbound DNS tới dns-fw: 8.8.8.8, 1.1.1.1 hết giờ; 169.254.169.253 vẫn trả lời (giới hạn đã biết) |
| CloudFormation | Dựng lại toàn bộ bằng `cfn/stack.yaml` | Đạt: CREATE_COMPLETE khoảng 1 phút; UserData xong 07:50:58 UTC; trên client-cfn TC0, TC2, TC3, TC4, TC5 cho kết quả giống hệ thống cũ; xoá stack sạch |

## Ghi chú

- Amazon DNS (169.254.169.253) không lọc được bằng security group hay NACL (theo tài liệu AWS), nên TC8 vẫn vượt được qua địa chỉ này. Đây là giới hạn của cách tự dựng firewall trên EC2; Route 53 Resolver DNS Firewall mới chặn được ở tầng này nhưng bị khoá trong Learner Lab.
- Stack CloudFormation dùng bucket riêng tên tự sinh và tài nguyên có hậu tố `-cfn`, để không đụng hệ thống đang chạy. Không tạo IAM role, chỉ dùng `LabInstanceProfile`.
- Chi phí: EC2 t3.micro chỉ chạy trong các buổi; stack CloudFormation chạy khoảng 20 phút rồi xoá; S3, Athena, CloudWatch chỉ vài KB đến vài MB dữ liệu.

## Kế hoạch tuần 4 (26/12/2026 – 01/01/2027)

Hoàn thiện README hướng dẫn chạy lại bằng CloudFormation, viết báo cáo cuối (kiến trúc, kết quả TC0–TC8, giới hạn, so sánh với Route 53 DNS Firewall), tính chi phí cuối, quay video demo dưới 10 phút, dọn tài nguyên.
