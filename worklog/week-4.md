# Worklog tuần 4 (26/12/2026 – 01/01/2027)

Sinh viên: Mai Viết Thành · MSSV 24110129 · Làm cá nhân (vai trò: toàn bộ)
Môi trường: AWS Academy Learner Lab, account 378279369127, us-east-1, VPC vpc-0e5911969f4e2ce36.
Giờ ghi theo giờ Việt Nam (UTC+7), ước lượng từ lúc bắt đầu tới commit/ảnh cuối của mỗi buổi.

| Ngày | Công việc | Giờ | AI hỗ trợ | Commit | Minh chứng |
|---|---|---|---|---|---|
| 29–30/12 | Rà lại nhận xét tuần 3, lên kế hoạch tuần 4 (kiểm thử tổng thể, hiệu năng, khả năng tự phục hồi, dashboard, chi phí, báo cáo cuối, video) | 1 | Đề xuất danh sách việc, soạn script tuần 4 | 49dfaf5 | – |
| 31/12 | Kiểm thử tổng thể (8 tên miền phải chặn, 11 tên miền phải cho qua), đo độ trễ, benchmark 2000 truy vấn; TC9 kill Unbound và sửa để tự khởi động lại; dashboard CloudWatch; so sánh Athena có/không lọc phân vùng; xem chi phí | 1,5 | Viết script 13–16 và `sql/06`, giải thích kết quả, sửa `01_setup_dnsfw.sh` | 49dfaf5, ddb3916 | `evidence/week-4/01`–`06b` |
| 01/01 | Đọc và rà báo cáo cuối (kiến trúc, kết quả TC0–TC9, giới hạn, so sánh với Route 53 DNS Firewall, chi phí) | 1 | Soạn nháp báo cáo cuối | – | báo cáo cuối |
| 01/01 | Chạy thử từng phần demo trước khi quay; sửa `sql/04`, `sql/05` chạy trên mọi ngày (bỏ lọc ngày) | 1,5 | Hướng dẫn từng bước, sửa SQL | 34cb130 | – |
| 01/01 | Phân tích luồng xử lý theo sơ đồ kiến trúc, tìm hiểu cách chặn client né firewall (hỏi thẳng Amazon DNS, kết nối thẳng bằng IP) | 0,5 | Giải thích, so sánh các hướng xử lý | – | – |
| 01/01 | TC8b: bật nftables trên client, chỉ cho DNS đi tới dns-fw, chặn cả DNS-over-TLS; chạy lại kiểm thử tổng thể sau khi bật | 0,5 | Viết script 17 | 34cb130, 5ecc0ae | `evidence/week-4/07` |
| 01/01 | Quay video demo | 1 | – | – | link video trong báo cáo |
| 01/01 | Viết worklog, nội dung báo cáo tuần 4 | 1 | Soạn nháp | (commit worklog) | `worklog/week-4.md` |
| **Tổng** | | **8 giờ** | | | |

## Kết quả kiểm thử

| TC | Nội dung | Kết quả |
|---|---|---|
| Kiểm thử tổng thể | 8 tên miền phải chặn (blocklist, threat-feed, policy), 11 tên miền phải cho qua | Đạt: chặn đúng 8/8, chặn nhầm 0/11 (31/12, chạy lại 01/01 giống hệt) |
| Độ trễ | Trung bình 20 lần qua dns-fw | Đã có cache: 0 ms; chưa có cache: khoảng 10 ms |
| Benchmark | 2000 truy vấn, 20 luồng song song | 133 truy vấn/giây, 15 giây; sau đó 20/20 truy vấn vẫn trả lời; giới hạn nằm ở máy client |
| TC9 | kill -9 Unbound | Trước khi sửa: không tự chạy lại (mặc định `Restart=no`). Sau khi thêm `Restart=on-failure`, `RestartSec=2`: tự phục hồi sau 2,6 giây; đã đưa vào `01_setup_dnsfw.sh` |
| Dashboard | `dnsfw-dashboard` 4 ô | Thấy khoảng 600 truy vấn bị chặn/phút lúc benchmark, đủ 5 zone RPZ |
| Athena | Có và không lọc phân vùng `dt` | Không lọc: 57,94 KB / 674 ms; lọc `dt='2026-12-22'`: 14,33 KB / 399 ms |
| TC8b | Client hỏi thẳng DNS khác để né firewall | Trước: 169.254.169.253 vẫn trả lời. Sau khi bật nftables: 8.8.8.8, 1.1.1.1, 169.254.169.253 đều hết giờ; qua dns-fw vẫn bình thường; bộ đếm chặn 3 gói |
| Chi phí | Learner Lab và Billing | Đã dùng khoảng 0,8 USD trên 50 USD; Billing tháng 12: 0,78 USD |

## Ghi chú

- `sql/04` chạy lại ngày 01/01 cho ngày 22/12: 440 truy vấn, NXDOMAIN 22,7%, TXT 68,2% (báo cáo tuần 3 ghi 428; 23,4%; 70,1%) vì một số log cuối ngày 22/12 được đẩy lên sau lần đo đầu. Kết luận không đổi.
- Luật nftables của TC8b nằm trong máy client nên người có quyền root vẫn gỡ được, và không chặn DNS-over-HTTPS (cổng 443). Chỉ Route 53 Resolver DNS Firewall mới lọc triệt để tại Amazon DNS, nhưng bị khoá trong Learner Lab.
- Sau khi quay video, dừng cả 2 EC2 để không tốn chi phí.

## Kế hoạc tiếp theo

- Rà soát lại các test case, chuẩn bị lý thuyết, nội dung báo cáo
- Chuẩn bị báo cáo hội đồng ngày 9/1/2027