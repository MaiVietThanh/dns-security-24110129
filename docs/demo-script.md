# Kịch bản demo (dưới 10 phút)

Đồ án: DNS Security với DNS firewall tự dựng (Unbound + RPZ) và phân tích query log trên AWS Learner Lab.
Sinh viên: Mai Viết Thành, 24110129.

## Chuẩn bị (trước khi quay, không tính giờ)

- Learner Lab: Start Lab, đợi chấm xanh. Start EC2 `dns-fw` và `client` (đợi 2/2 checks).
- Mở sẵn các tab: (1) sơ đồ `docs/architecture/architecture.png`, (2) Session Manager vào `client`, (3) CloudWatch dashboard `dnsfw-dashboard`, (4) Athena query editor (database `dnslogs`), (5) Gmail nhận cảnh báo, (6) CloudFormation, (7) GitHub repo.
- Trên client: `sudo -i`, `cd ~`, chạy `clear`. Phóng to chữ terminal (Ctrl +).
- Góc màn hình luôn thấy Account ID và Region us-east-1.

## Kịch bản

| Phút | Nói gì | Làm gì |
|---|---|---|
| 0:00–1:00 | Giới thiệu đề tài. Route 53 Resolver DNS Firewall và Query logging bị chặn quyền trong Learner Lab (minh chứng tuần 1), nên em tự dựng DNS firewall bằng Unbound + RPZ trên EC2, giữ cùng chức năng: cho phép, chặn, ghi đè, cảnh báo. | Mở sơ đồ kiến trúc, chỉ luồng: client → dns-fw (5 zone RPZ) → log → S3 → Athena; CloudWatch alarm → SNS email. |
| 1:00–3:00 | Chạy kiểm thử tổng thể: tên miền độc hại bị chặn, tên miền bình thường vẫn chạy. | Trên client: `bash 13_full_test.sh 172.31.25.34`. Chỉ vào: blocklist NXDOMAIN, threat-feed NODATA, facebook.com trả IP dns-fw, kết quả **chặn đúng 8/8, chặn nhầm 0/11**. Chạy thêm `curl -s http://facebook.com \| grep h1` để thấy trang chặn. |
| 3:00–5:00 | Mô phỏng tấn công DNS tunneling và DGA (TC6), dùng Athena phát hiện và so với lưu lượng bình thường (TC1). | Chạy `bash 09_tc6_tunneling.sh dga` (khoảng 30 giây) trong khi nói. Sang Athena mở saved query `04_nxdomain_txt_ratio`: ngày TC1 NXDOMAIN 1,1%, ngày TC6 23,4%, TXT 70,1%. Mở `05_tunneling_suspect`: bắt đúng 1 cửa sổ 10 phút, 300 subdomain, độ dài TB 68,6; dữ liệu TC1 trả 0 dòng (không báo nhầm). |
| 5:00–6:30 | Giám sát và cảnh báo. | Mở dashboard: biểu đồ truy vấn bị chặn vọt lên, số lần theo 5 zone, log mới nhất. Mở Gmail: email ALARM / OK của SNS. Mở Athena câu liệt kê truy vấn BLOCK hôm nay (ảnh tuần 4/05c). |
| 6:30–7:30 | Threat feed tự cập nhật hằng ngày và kiểm tra trước khi nạp. | Trên dns-fw (hoặc chiếu ảnh tuần 3/02, 03): cron 02:00 UTC, 675 tên miền từ dữ liệu URLhaus, nạp thử bằng Unbound tạm trước. |
| 7:30–8:30 | Độ bền và bảo mật. | Chiếu ảnh TC9: trước khi sửa Unbound chết là mất DNS; sau khi thêm `Restart=on-failure` tự khôi phục sau 2,6 giây. TC8: siết outbound client-sg chặn được 8.8.8.8, 1.1.1.1; Amazon DNS 169.254.169.253 vẫn vượt được, đây là giới hạn đã biết vì SG/NACL không lọc được. |
| 8:30–9:30 | Hạ tầng dưới dạng mã. | Mở CloudFormation: chiếu `cfn/stack.yaml` và ảnh tuần 3/24–26 (stack dựng lại toàn bộ trong khoảng 1 phút, test case chạy đúng). Không tạo stack thật lúc quay vì phải chờ. |
| 9:30–10:00 | Chi phí và kết luận. | Chi phí thực tế 0,8 USD / 50 USD (ảnh tuần 4/06). Kết luận: đạt mục tiêu chặn + phát hiện; giới hạn Amazon DNS; hướng tiếp: Route 53 DNS Firewall khi có quyền, phát hiện DGA bằng ML. |

## Mẹo khi quay

- Quay bằng OBS hoặc Xbox Game Bar (Win + G), 1080p, bật micro.
- Nếu một lệnh chạy lâu, nói tiếp phần giải thích, không cắt video.
- Quay xong xem lại một lượt: chữ đọc được, thấy Account ID, không lộ gmail cá nhân.
- Lưu bản dự phòng (YouTube không công khai hoặc Google Drive) và để link trong README.
