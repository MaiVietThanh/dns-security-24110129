# Script tuần 2

| File | Chạy ở đâu | Việc |
|---|---|---|
| `01_setup_dnsfw.sh` | dns-fw, 1 lần | Cài Unbound, nginx; lấy cấu hình từ repo; đưa RPZ lên S3; bật dịch vụ |
| `02_sync_rpz.sh` | dns-fw (cron 30 phút) | Tải RPZ từ S3, nạp thử bằng Unbound tạm, đúng mới thay file và reload |
| `03_setup_client.sh` | client, 1 lần | Trỏ systemd-resolved về IP dns-fw |
| `04_test_cases.sh` | client | Chạy TC2, TC3 (thử), TC4, TC5 và tên miền bình thường |
| `05_install_cron.sh` | dns-fw, 1 lần | Cài `ship_logs.py`, cron 5 phút đẩy log, 30 phút tải RPZ |
| `06_tc1_background.sh` | client | TC1: lưu lượng DNS nền 30 phút |
| `ship_logs.py` | dns-fw (cron 5 phút) | Log Unbound → JSON (tên trường như Route 53 query log) → `s3://dnsfw-24110129-logs/querylogs/dt=YYYY-MM-DD/` |

Các file đã chạy thử trên máy Ubuntu với Unbound 1.19 ngày 13/12/2026 (cú pháp cấu hình, 5 zone RPZ, định dạng log, `ship_logs.py --dry-run`). Kết quả trên AWS ở `evidence/week-2/`.
