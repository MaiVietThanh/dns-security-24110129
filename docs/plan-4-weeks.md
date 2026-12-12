# Kế hoạch 4 tuần: DNS Security (Route 53 Resolver, Unbound, Athena)

Lập 06/12/2026, cập nhật 11/12/2026 · Mai Viết Thành (24110129)

## Tổng quan

Đồ án làm trong 4 tuần, từ 04/12/2026 đến 01/01/2027, mỗi tuần kết thúc bằng một buổi báo cáo tiến độ (BC) với thầy, mỗi tuần khoảng 10 giờ (yêu cầu tối thiểu 8 giờ), chia thành 4 buổi lab 2–3 giờ. Lịch theo mốc chính thức: BC tuần 1 ngày 11/12, BC tuần 2 ngày 18/12, BC tuần 3 ngày 25/12, BC tuần 4 ngày 01/01/2027, báo cáo phản biện 04/01/2027, báo cáo hội đồng 12/01/2027.

| Tuần | Thời gian | Mục tiêu cuối tuần | Giờ dự kiến |
| --- | --- | --- | --- |
| 1 | 04–11/12/2026 (BC 11/12) | Thầy duyệt hướng thay thế; quyền AWS đã kiểm tra; repo Git và S3 sẵn sàng | 9 |
| 2 | 12–18/12/2026 (BC 18/12) | Client bị chặn tên miền; log JSON lên S3; Athena đọc được | 11 |
| 3 | 19–25/12/2026 (BC 25/12) | Threat feed tự động; phát hiện tunneling; email cảnh báo; CloudFormation dựng lại được | 11 |
| 4 | 26/12/2026–01/01/2027 (BC 01/01) | Kiểm thử đủ TC1–TC9; báo cáo cuối, video ≤ 10 phút, chi phí thực tế | 10 |

Quy ước cho mọi buổi:

- Vùng **us-east-1**, chỉ dùng LabRole/LabInstanceProfile, không tạo IAM user/role.
- Mọi tài nguyên gắn tag `Project=dns-security`, `Owner=24110129`.
- Mỗi thao tác quan trọng chụp ảnh có **Account ID, Region, giờ** và lưu vào `docs/evidence/` với tên `YYYYMMDD-tuanN-mota.png`.
- Cuối buổi: commit Git, ghi worklog, stop EC2 (checklist ở cuối tài liệu).
- Mỗi mục có AI hỗ trợ thì ghi vào cột "AI hỗ trợ" của worklog; phải tự giải thích được mọi dòng cấu hình.

## Tuần 1 (04–11/12, BC 11/12): chuẩn bị, kiểm tra quyền, thiết kế

Kết quả cuối tuần: thầy đồng ý hướng thay thế, biết chắc quyền nào dùng được, có repo Git và bucket S3.

**Buổi 1 (2 giờ): nộp báo cáo, tạo repo**

- [x] Gửi báo cáo sơ bộ cho thầy, xin chấp thuận dùng Unbound thay DNS Firewall
- [x] Tạo repo GitHub riêng tư `dns-security-24110129` với các thư mục `infra/`, `dns-fw/`, `athena/`, `tests/`, `docs/evidence/`, `README.md`, `.gitignore` (loại `*.pem`, file credentials)
- [x] Tạo file `docs/worklog.md` và ghi buổi đầu tiên

**Buổi 2 (2,5 giờ): minh chứng Route 53 và kiểm tra quyền**

- [x] Start lab, chọn us-east-1, chụp trang Learner Lab có Account ID
- [x] Thử lại Query logging với đích **S3 bucket**, chụp lỗi `CreateResolverQueryLogConfig` (có Account ID, giờ)
- [x] Tạo bucket `dnsfw-24110129-logs` (chặn public access, tag), tạo 3 prefix `querylogs/`, `lists/`, `athena-results/`, đặt lifecycle xóa sau 30 ngày
- [x] Athena: đặt Query result location = `s3://dnsfw-24110129-logs/athena-results/`, chạy `CREATE DATABASE dnslogs;`
- [x] Ghi kết quả từng dòng vào bảng kiểm tra quyền (mục 9.1 của báo cáo)

**Buổi 3 (2,5 giờ): EC2 thử và quyền từ instance**

- [x] Tạo 1 EC2 t3.micro Amazon Linux 2023 gắn **LabInstanceProfile**, tag đầy đủ
- [x] Thử kết nối bằng Session Manager; nếu không được thì EC2 Instance Connect
- [x] Trên máy: `aws sts get-caller-identity`, `aws s3 cp` một file thử lên `lists/` rồi tải về, `aws logs describe-log-groups`
- [x] Thử `sudo dnf install -y unbound nginx amazon-cloudwatch-agent` xem kho có đủ gói không
- [x] Thử tạo SNS topic `dnsfw-alerts`, đăng ký email, xác nhận email
- [x] Terminate EC2 thử (hoặc giữ làm dns-fw ở tuần 2)

**Buổi 4 (2 giờ): chốt thiết kế**

- [x] Cập nhật sơ đồ kiến trúc nếu kết quả kiểm tra quyền khác dự kiến
- [x] Đọc tài liệu: Unbound `RPZ (Response Policy Zone)`, `unbound-control`; Athena JSON SerDe, partition projection
- [x] Commit sơ đồ, bảng quyền, ảnh minh chứng; nộp worklog tuần 1

**Nếu bị chặn:** instance không ghi được S3 thì dự phòng tải log lên S3 bằng CloudShell; Session Manager không được thì dùng EC2 Instance Connect.

## Tuần 2 (12–18/12, BC 18/12): dựng tính năng chính và thử từng thành phần

Kết quả cuối tuần: client bị chặn tên miền trong blocklist, log JSON nằm trên S3 và Athena đọc được.

**Buổi 1 (3 giờ): dns-fw chạy Unbound**

- [ ] Dùng lại tài nguyên đã tạo ở tuần 1: `dnsfw-sg`, `client-sg`, bucket S3, log group `dnsfw-querylogs`, SNS `dnsfw-alerts` (tên SG không được bắt đầu bằng `sg-`)
- [ ] Tạo EC2 `dns-fw` (t3.micro, LabInstanceProfile, tag), ghi lại IP private
- [ ] Cài gói; kiểm tra `unbound -V` (cần ≥ 1.14 để có đủ hành động RPZ); kiểm tra cổng 53: `sudo ss -lntup | grep ':53 '`
- [ ] Viết `dns-fw/dnsfw.conf`: bind 127.0.0.1 + IP private, `access-control`, các tùy chọn log, `module-config: "respip validator iterator"`, 5 khối `rpz:` theo thứ tự allowlist → blocklist → threat-feed → policy → watchlist (watchlist đặt `rpz-action-override: disabled`), `remote-control`, `forward-zone` tới 169.254.169.253
- [ ] `sudo unbound-control-setup`, `unbound-checkconf`, `systemctl enable --now unbound`, `unbound-control status`
- [ ] Trên dns-fw: `dig @127.0.0.1 example.com` trả IP thật

**Buổi 2 (3 giờ): client, blocklist, trang chặn**

- [ ] Tạo EC2 `client` (t3.micro, `client-sg`), đặt `DNS=<IP dns-fw>` trong `/etc/systemd/resolved.conf`, restart systemd-resolved
- [ ] Viết 4 file RPZ (`allowlist.rpz`, `blocklist.rpz`, `policy.rpz`, `watchlist.rpz`; mỗi tên miền 2 dòng: tên và `*.tên`), upload lên `s3://…/lists/`
- [ ] Script nhỏ tải các file `.rpz` từ S3 về `/etc/unbound/rpz/`, chạy unbound-checkconf rồi reload Unbound
- [ ] Cấu hình nginx trả trang “Tên miền bị chặn” trên cổng 80
- [ ] Chạy TC2 (NXDOMAIN), TC4 (trang chặn qua HTTP), TC5 (ALERT: xem log có dòng `rpz: applied [watchlist]` không; không có thì chuyển watchlist sang `local-zone ... inform`), chụp kết quả `dig`

**Buổi 3 (3 giờ): log lên S3**

- [ ] Xem log thật trong `/var/log/unbound/unbound.log`, chép vài dòng mẫu vào `docs/log-samples.txt`
- [ ] Viết `ship_logs.py`: đọc phần log mới (lưu vị trí đã đọc), parse dòng `reply` và `info`, xuất JSON theo schema mục 8, nén `.json.gz`, ghi `s3://…/querylogs/dt=YYYY-MM-DD/`
- [ ] Chạy tay một lần, kiểm tra file trên S3; thêm cron 5 phút/lần

**Buổi 4 (2 giờ): Athena**

- [ ] Tạo bảng `dnslogs.query_logs` (JSON SerDe, partition projection theo `dt`)
- [ ] Chạy truy vấn 10.1 (bị chặn) và 10.2 (top tên miền), chụp kết quả và Data scanned
- [ ] Chạy TC1 (lưu lượng nền 30 phút) để có dữ liệu so sánh
- [ ] Commit cấu hình, script, file `.sql`; worklog tuần 2; stop EC2

**Nếu bị chặn:** định dạng log khác dự kiến thì sửa parser trước, chưa viết truy vấn; Unbound không chạy thì xem `journalctl -u unbound`.

## Tuần 3 (19–25/12, BC 25/12): tích hợp, bảo mật, giám sát, IaC

Kết quả cuối tuần: threat feed tự cập nhật, Athena phát hiện được tunneling mô phỏng, có email cảnh báo và dựng lại toàn bộ bằng CloudFormation.

**Buổi 1 (3 giờ): threat feed tự động**

- [ ] Viết `update_lists.sh`: tải danh sách từ S3 và URLhaus, trích hostname, bỏ IP, chuẩn hóa, loại trùng, trừ allowlist
- [ ] Sinh `threat-feed.rpz` (`CNAME *. = NODATA, tăng serial`), chạy `unbound-checkconf`, lỗi thì giữ bản cũ, đúng thì `unbound-control reload`
- [ ] Thêm cron chạy hằng ngày; chạy TC3 (`dig A`, `dig AAAA`, mong đợi NOERROR không có bản ghi) và TC7 (thêm tên miền mới vào S3)

**Buổi 2 (3 giờ): phát hiện bất thường**

- [ ] Chạy TC6: 300 truy vấn tên ngẫu nhiên `*.tunnel-demo.example.com TXT`, ghi giờ bắt đầu/kết thúc
- [ ] Chạy truy vấn 10.3 (tỉ lệ NXDOMAIN, TXT) và 10.4 (cửa sổ 10 phút, ngưỡng 100 subdomain, 50 ký tự)
- [ ] So kết quả TC6 với TC1: chỉnh ngưỡng nếu có cảnh báo nhầm; ghi lại lý do chỉnh
- [ ] Lưu các truy vấn thành saved queries và file `athena/*.sql`

**Buổi 3 (3 giờ): giám sát và bảo mật**

- [ ] Cài CloudWatch agent, gửi `unbound.log` lên log group `dnsfw-querylogs` (retention 7 ngày)
- [ ] Metric filter đếm dòng chặn (pattern lấy từ log thật), alarm ≥ 1/phút → SNS `dnsfw-alerts`; chạy TC2, chụp email
- [ ] Rà soát bảo mật: bucket chặn public và mã hóa, SG không mở 0.0.0.0/0 cho cổng 53, không có credentials trong Git
- [ ] Chạy TC8 (đi đường vòng qua 8.8.8.8 và Amazon DNS), ghi nhận giới hạn

**Buổi 4 (2 giờ): CloudFormation**

- [ ] Viết `infra/stack.yaml`: bucket, 2 SG, 2 EC2 (user data cài Unbound, nginx, script, cron), SNS topic, alarm, tag cho mọi tài nguyên
- [ ] Xóa tài nguyên tạo tay, deploy stack, chạy lại TC2 để chứng minh dựng lại được
- [ ] Commit, worklog tuần 3, stop EC2

* [ ] (Mở rộng, nếu còn thời gian) Bật GuardDuty; ghi lại các finding DNS trong lúc chạy TC3, TC6 và so sánh với kết quả Athena (phát hiện được gì, độ trễ, chi phí)

**Nếu bị chặn:** CloudFormation không chạy được thì viết `infra/deploy.sh` bằng AWS CLI chạy trong CloudShell; URLhaus cần Auth-Key thì đăng ký miễn phí hoặc dùng bản hostfile.

## Tuần 4 (26/12–01/01, BC 01/01): kiểm thử tổng thể, chi phí, báo cáo, demo

Kết quả cuối tuần: bảng số liệu đánh giá, báo cáo cuối, video demo ≤ 10 phút, chi phí thực tế và tài khoản đã dọn sạch.

**Buổi 1 (3 giờ): kiểm thử tổng thể**

- [ ] Chạy lần lượt TC1–TC9 trong một phiên, ghi giờ và kết quả vào bảng kiểm thử
- [ ] Đo chỉ số: tỉ lệ chặn đúng, chặn nhầm, độ trễ Athena và email, Query time của `dig` có/không qua dns-fw
- [ ] Benchmark dns-fw (script `dig` song song), ghi số truy vấn/giây và CPU
- [ ] TC9: stop Unbound, đo thời gian khôi phục

**Buổi 2 (2 giờ): chi phí và tối ưu**

- [ ] So Athena có/không lọc `dt`: ghi Run time và Data scanned
- [ ] Ghi số tiền đã dùng trên trang Learner Lab, so với ước tính 2,6 USD
- [ ] Liệt kê cách tối ưu đã làm (stop EC2, lifecycle, lọc partition, retention ngắn)

**Buổi 3 (3 giờ): video demo và dọn dẹp**

- [ ] Quay video ≤ 10 phút theo kịch bản: sơ đồ → `dig` trước/sau blocklist → trang chặn, ALERT → TC6 → Athena 10.1, 10.4 → email SNS → dựng lại bằng CloudFormation
- [ ] Tải kết quả Athena (CSV) và vài file log mẫu về repo
- [ ] Xóa stack, bucket, log group, SNS topic; chụp màn hình EC2 và S3 trống làm minh chứng dọn dẹp

**Buổi 4 (2 giờ): báo cáo cuối**

- [ ] Viết báo cáo cuối: tách rõ kết quả dự kiến và kết quả đo thật, chèn ảnh minh chứng
- [ ] So sánh với Route 53 DNS Firewall và nêu giới hạn (bypass, tunneling chậm, điểm lỗi đơn)
- [ ] Ghi phần dùng AI, hướng Phase 2–3; hoàn thiện README; nộp worklog tuần 4
- [ ] Ôn giải thích từng dòng cấu hình Unbound, script, SQL, CloudFormation cho buổi vấn đáp

## Sau tuần 4: phản biện và hội đồng

Từ 02/01 đến 12/01/2027 không làm thêm tính năng; chỉ chuẩn bị bảo vệ. Hệ thống trên AWS đã dọn ở tuần 4, nên demo trực tiếp dùng CloudFormation dựng lại trước buổi báo cáo, còn video là bản dự phòng.

**Báo cáo phản biện (04/01/2027)**

- [ ] Làm slide 10–12 trang: vấn đề, yêu cầu đề tài, lỗi phân quyền Learner Lab, kiến trúc, kết quả đo, giới hạn, chi phí
- [ ] Chuẩn bị trả lời câu hỏi khó: vì sao không dùng DNS Firewall, bypass qua Amazon DNS, ngưỡng tunneling chọn thế nào, phần nào AI hỗ trợ
- [ ] Dựng lại stack trong phiên lab mới trước giờ báo cáo, chạy thử TC2 và TC6

**Báo cáo hội đồng (12/01/2027)**

- [ ] Sửa báo cáo và slide theo góp ý phản biện, ghi lại các điểm đã sửa
- [ ] Tập trình bày ≤ 10 phút và demo; ôn giải thích từng dòng cấu hình, script, SQL, CloudFormation
- [ ] Xóa stack sau buổi bảo vệ, ghi chi phí cuối cùng

## Checklist cuối mỗi buổi và mẫu worklog

Làm đủ 5 việc này trước khi bấm End Lab:

1. Stop mọi EC2 đang chạy (EC2 sẽ tự start lại ở phiên sau, nhớ stop lại).
2. Kiểm tra không còn tài nguyên tốn tiền ngoài dự kiến (EC2, NAT, VPN, Elastic IP không gắn).
3. Lưu ảnh minh chứng vào `docs/evidence/`.
4. Commit và push Git.
5. Ghi một dòng worklog.

| Ngày | Tuần | Công việc | Giờ | Vai trò | AI hỗ trợ | Minh chứng |
| --- | --- | --- | --- | --- | --- | --- |
| 05/12/2026 | 1 | Thử DNS Firewall, Query logging, log group trong Learner Lab | 1,5 | Cá nhân (toàn bộ) | Hỏi cách thao tác console | 3 ảnh lỗi/thành công |
|  |  |  |  |  |  |  |
