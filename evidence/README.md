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

## Tuần 2

Ảnh terminal là phiên Session Manager trên EC2, giờ theo UTC (lệnh `date` ở đầu ảnh).

| Ảnh | Ngày | Nội dung |
|---|---|---|
| [01](week-2/01-dnsfw-sg-them-cong-80.png) | 15/12 | `dnsfw-sg` thêm HTTP 80 từ 172.31.0.0/16 cho trang chặn (tổng 3 rule) |
| [02](week-2/02-ec2-dns-fw.png) | 15/12 | EC2 `dns-fw` t3.micro, IP private 172.31.25.34, IAM role LabRole, `dnsfw-sg` |
| [03](week-2/03-cai-dns-fw.png) | 15/12 | Chạy `01_setup_dnsfw.sh`: Unbound 1.17.1, nghe 127.0.0.1:53 và 172.31.25.34:53, nginx OK. Lần đầu lỗi do cấu hình nháp tuần 1 |
| [04a](week-2/04a-servfail-dnssec.png) | 15/12 | Lỗi: bật DNSSEC validator thì `amazon.com` SERVFAIL ("no signatures from 169.254.169.253") |
| [04](week-2/04-dns-fw-dig-thu.png) | 15/12 | Sau khi bỏ validator: `amazon.com` NOERROR có IP, `example.net` NXDOMAIN (`rpz: applied [blocklist]`), đủ 5 zone RPZ |
| [05](week-2/05-ec2-client.png) | 16/12 | EC2 `client` t3.micro, IP private 172.31.23.153, `client-sg`, LabRole |
| [06](week-2/06-client-tro-dns.png) | 16/12 | Client trỏ systemd-resolved về dns-fw: `DNS Servers 172.31.25.34`, `DNS Domain ~.` |
| [07](week-2/07-tc2-blocklist-nxdomain.png) | 16/12 | TC0 `amazon.com` có IP; allowlist `www.example.net` có IP; TC2 `example.net`, `a.example.net` NXDOMAIN |
| [07a](week-2/07a-test-cases-day-du.png) | 16/12 | Ảnh gốc đầy đủ của `04_test_cases.sh` (ảnh 07–09 cắt từ ảnh này) |
| [08](week-2/08-tc4-trang-chan.png) | 16/12 | TC4 policy: `facebook.com` trả IP dns-fw 172.31.25.34, HTTP ra trang "Tên miền bị chặn" |
| [09](week-2/09-tc5-watchlist.png) | 16/12 | TC3 thử: `example.org` A/AAAA NOERROR không bản ghi (NODATA); TC5: `wikipedia.org` vẫn có IP; hỏi thẳng dns-fw NXDOMAIN |
| [10](week-2/10-log-rpz-applied.png) | 16/12 | Log dns-fw: `rpz: applied` đủ 5 zone với IP client; `[watchlist] wikipedia.org. rpz-disabled` (ALERT ghi log, không chặn) |
| [11](week-2/11-cap-nhat-blocklist-tu-s3.png) | 16/12 | Sửa `blocklist.rpz` trên S3 (thêm `neverssl.com`), `sync_rpz.sh` nạp lại: client từ có IP thành NXDOMAIN |
| [12](week-2/12-ship-logs-dry-run.png) | 17/12 | `ship_logs.py --dry-run`: 271 dòng log → 151 bản ghi JSON, có account_id, vpc_id lấy từ metadata EC2 |
| [13](week-2/13-ship-logs-len-s3.png) | 17/12 | Chạy `ship_logs.py`: ghi `.json.gz` vào `querylogs/dt=2026-12-15/16/17/`; đọc lại 3 bản ghi JSON từ S3 |
| [14](week-2/14-s3-querylogs-dt.png) | 17/12 | S3 console: phân vùng `dt=2026-12-17/` có file chạy tay (19:08) và file cron tự ghi (19:10) |
| [15](week-2/15-cron-ship-logs.png) | 17/12 | `/etc/cron.d/dnsfw` (5 phút đẩy log, 30 phút tải RPZ); log cron ghi S3 lúc 12:10, 12:15, 12:20 UTC |
| [16](week-2/16-athena-bang-query-logs.png) | 17/12 | Athena: database `dnslogs`, bảng `query_logs` (partition projection theo `dt`), `SELECT ... LIMIT 10` đọc được log từ S3, quét 4.32 KB |
| [17](week-2/17-tc1-luu-luong-nen.png) | 17/12 | TC1 lưu lượng nền trên client: 13:25:05–13:55:08 UTC, 593 truy vấn trong 30 phút |
| [18](week-2/18-athena-bi-chan.png) | 17/12 | `sql/02_blocked_alerted.sql`: đủ 5 zone (allowlist, blocklist, threat-feed, policy, watchlist ALERT), 684 ms, quét 6.69 KB |
| [19](week-2/19-athena-top-ten-mien.png) | 17/12 | `sql/03_top_domains.sql`: top 20 tên miền, có các tên miền nền của TC1, 537 ms, quét 6.69 KB |

## Tuần 3

Ảnh terminal là phiên Session Manager trên EC2.

| Ảnh | Ngày | Nội dung |
|---|---|---|
| [01](week-3/01-cai-dat-tuan3.png) | 21/12 | dns-fw `git pull` lên commit de5bbd8, chạy `08_install_week3.sh`: cài script threat feed, `/etc/cron.d/dnsfw` có 3 lịch (5 phút đẩy log, 30 phút tải RPZ, 02:00 UTC cập nhật threat feed) |
| [02a](week-3/02a-urlhaus-410.png) | 21/12 | Lỗi: link hostfile cũ của URLhaus trả HTTP 410 (đã gỡ, nay phải có Auth-Key). Script không dừng hệ thống: chỉ dùng danh sách bổ sung, vẫn kiểm tra rồi nạp RPZ. Sửa: đổi nguồn sang bản hostfile dựng từ dữ liệu URLhaus (malware-filter) |
| [02](week-3/02-cap-nhat-threat-feed.png) | 21/12 | Sau khi sửa nguồn (commit bc6ab49): tải 675 tên miền URLhaus, bổ sung 1 (`example.org`), 1 tên bị loại vì trùng allowlist, ghi 675 tên; Unbound kiểm tra rồi nạp `threat-feed` serial 2026122108 |
| [03](week-3/03-tc3-threat-feed-that.png) | 21/12 | TC3 với tên miền thật trong feed URLhaus: client hỏi `123.ywxww.net` A và AAAA qua dns-fw 172.31.25.34, đều NOERROR, ANSWER 0 (NODATA), cờ `aa` do RPZ trả lời |
| [03b](week-3/03b-log-rpz-nodata.png) | 21/12 | Log dns-fw: `rpz: applied [threat-feed] 123.ywxww.net. rpz-nodata 172.31.23.153` (đúng IP client), reply NOERROR |
| [04a](week-3/04a-tc7-truoc.png) | 21/12 | TC7 trước: client hỏi `www.example.com`, có 2 IP |
| [04b](week-3/04b-tc7-cap-nhat-s3.png) | 21/12 | TC7: thêm `www.example.com` vào `s3://dnsfw-24110129-logs/lists/threat-extra.txt`, chạy `update_threat_feed.sh`: bổ sung 2 tên, feed 676 tên, có dòng `www.example.com CNAME *.` |
| [04c](week-3/04c-tc7-sau.png) | 21/12 | TC7 sau: client xoá cache, hỏi lại `www.example.com`: NOERROR, ANSWER 0, cờ `aa` (bị chặn NODATA) |
| [05](week-3/05-s3-lists-archive.png) | 21/12 | S3 `lists-archive/`: 4 bản `threat-feed-<giờ UTC>.rpz` lưu trước mỗi lần cập nhật (346 B, 249 B khi chưa có URLhaus; 19.6 KB khi có 675 tên), dùng để khôi phục nếu bản mới lỗi |
| [06](week-3/06-tc6-tunnel.png) | 22/12 | TC6 tunneling trên client: 300 truy vấn TXT `<40 ký tự ngẫu nhiên>.<i>.tunnel-demo.example.com`, 06:45:56–06:47:32 UTC |
| [07](week-3/07-tc6-dga.png) | 22/12 | TC6 DGA trên client: 100 tên miền `.com` ngẫu nhiên, 06:48:10–06:48:41 UTC |
| [08](week-3/08-athena-nxdomain-txt.png) | 22/12 | `sql/04` theo ngày, client 172.31.23.153: 17/12 (TC1) 727 truy vấn, NXDOMAIN 1.1%, TXT 0%; 22/12 (TC6) 428 truy vấn, NXDOMAIN 23.4% (100 = đúng số tên DGA), TXT 70.1% (300 = đúng số truy vấn tunneling). 535 ms, quét 26.68 KB |
| [09](week-3/09-athena-tunneling.png) | 22/12 | `sql/05` (từ 12/12 đến nay, cửa sổ 10 phút, ngưỡng > 100 subdomain và độ dài TB > 50): đúng 1 dòng, cửa sổ 06:40 UTC 22/12, client 172.31.23.153, `example.com`, 300 truy vấn, 300 subdomain khác nhau, dài TB 68.6. Không có dòng nào của các ngày khác (kể cả TC1 17/12). 597 ms, quét 32.50 KB |
| [10](week-3/10-athena-tc1-khong-bao-nham.png) | 22/12 | `sql/05` chỉ ngày 17/12 (TC1 lưu lượng nền 593 truy vấn): 0 dòng, không báo nhầm với ngưỡng 100 subdomain / độ dài TB 50. 758 ms, quét 13.27 KB |
| [11](week-3/11-athena-saved-queries.png) | 22/12 | Athena Saved queries: `04_nxdomain_txt_ratio`, `05_tunneling_suspect` (workgroup primary) |
