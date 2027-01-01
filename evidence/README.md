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
| [12](week-3/12-cwagent-running.png) | 23/12 | dns-fw lên commit 6d95089, chạy `11_setup_cwagent.sh`: cài amazon-cloudwatch-agent 1.300075.0, cấu hình hợp lệ, `"status": "running"` (12:39:47 UTC) |
| [13](week-3/13-log-group-unbound.png) | 23/12 | Log group `dnsfw-querylogs` (retention 1 tuần): stream `i-0c3efaf84ed1fe0c1-unbound` do agent tạo, sự kiện cuối 12:39:49 UTC; chưa có metric filter |
| [14](week-3/14-tao-alarm.png) | 23/12 | CloudShell chạy `12_create_alarm.sh`: thử pattern khớp đúng dòng 1 2 3 (blocklist, threat-feed, policy), không khớp allowlist và watchlist; tạo metric filter và alarm `dnsfw-blocked-queries` (ngưỡng 1.0, trạng thái ban đầu INSUFFICIENT_DATA) gửi SNS `dnsfw-alerts` |
| [15](week-3/15-alarm-in-alarm.png) | 23/12 | Client hỏi `example.net` 3 lần (bị blocklist chặn, `+short` không in IP); alarm `dnsfw-blocked-queries` chuyển sang **In alarm**, Actions enabled (12:4x UTC) |
| [16](week-3/16-email-canh-bao.png) | 23/12 | Email SNS "ALARM: dnsfw-blocked-queries" lúc 12:44:10 UTC: OK → ALARM vì datapoint 3.0 (12:43, đúng 3 truy vấn bị chặn) ≥ ngưỡng 1.0. Link hủy đăng ký đã làm mờ (email cá nhân) |
| [16b](week-3/16b-email-ok.png) | 23/12 | Email "OK": 12:43:10 INSUFFICIENT_DATA → OK (alarm mới tạo); 12:45:10 ALARM → OK (hết truy vấn bị chặn). Link hủy đăng ký đã làm mờ |
| [17a](week-3/17a-s3-block-public.png) | 23/12 | Rà soát bảo mật: bucket `dnsfw-24110129-logs` Block all public access = On, không có bucket policy |
| [17b](week-3/17b-s3-ma-hoa.png) | 23/12 | Default encryption SSE-S3, Bucket Key bật, chặn SSE-C |
| [18](week-3/18-dnsfw-sg.png) | 23/12 | `dnsfw-sg` (sg-08ac2373238490e85) inbound: DNS UDP/TCP 53 và HTTP 80 chỉ từ 172.31.0.0/16, không mở 0.0.0.0/0 |
| [19](week-3/19-git-grep-khong-lo-bi-mat.png) | 23/12 | Dùng `git grep` tìm chuỗi khoá AWS, khoá riêng RSA/OpenSSH và mật khẩu trong repo: không có kết quả, không lộ thông tin bí mật |
| [20](week-3/20-tc8-truoc-khi-siet.png) | 23/12 | TC8 trước khi siết `client-sg` (13:01:37 UTC): client hỏi thẳng 8.8.8.8, 1.1.1.1, 169.254.169.253 đều có IP thật của `example.net` (né được dns-fw); đường bình thường qua dns-fw vẫn NXDOMAIN |
| [21](week-3/21-client-sg-outbound.png) | 23/12 | Siết outbound của `client-sg` (sg-0517c87c925a2d1a5): bỏ All traffic, chỉ còn HTTPS 443 và HTTP 80 ra 0.0.0.0/0, DNS UDP/TCP 53 tới dns-fw 172.31.25.34/32 |
| [22](week-3/22-tc8-sau-khi-siet.png) | 23/12 | TC8 sau khi siết (13:05:05 UTC): 8.8.8.8 và 1.1.1.1 hết giờ (bị SG chặn); Amazon DNS 169.254.169.253 vẫn trả IP (giới hạn đã biết: SG/NACL không lọc được Amazon DNS); qua dns-fw vẫn NXDOMAIN |
| [23](week-3/23-cfn-tham-so.png) | 24/12 | CloudFormation tạo stack `dnsfw-stack` từ `cfn/stack.yaml`: tham số VpcId vpc-0e5911969f4e2ce36, LabInstanceProfile (không tạo IAM role), AMI AL2023 mới nhất qua SSM, log group `dnsfw-querylogs`, RepoUrl GitHub. Email nhận cảnh báo đã làm mờ |
| [24](week-3/24-cfn-create-complete.png) | 24/12 | Stack `dnsfw-stack` CREATE_COMPLETE lúc 14:50:30 (giờ VN), khoảng 1 phút: 29 sự kiện, tạo LogsBucket, DnsFwSG, ClientSG, DnsFwInstance, ClientInstance, AlertTopic, BlockedFilter, BlockedAlarm |
| [25](week-3/25-cfn-outputs.png) | 24/12 | Outputs của stack: dns-fw-cfn i-01f2c51d63c6679f8 (IP 172.31.9.180), client-cfn i-031b4041ebfb089bc, bucket riêng `dnsfw-stack-logsbucket-zbrkogl8lykc`, SNS `dnsfw-alerts-cfn` |
| [26](week-3/26-cfn-test-cases.png) | 24/12 | Hệ thống dựng bằng CloudFormation chạy đúng: UserData XONG 07:50:58 UTC; trên client-cfn TC0/TC0b có IP, TC2 NXDOMAIN, TC3 NODATA, TC4 facebook.com → 172.31.9.180 + trang chặn, TC5 có IP |
| [27a](week-3/27a-cfn-empty-bucket.png) | 24/12 | Dọn dẹp: làm rỗng bucket của stack (7 object, 21.3 KB) trước khi xoá stack |
| [27b](week-3/27b-cfn-delete-stack.png) | 24/12 | Đã xoá stack `dnsfw-stack` (Delete initiated, stack không còn trong danh sách Active); stack Learner Lab giữ nguyên |

## Tuần 4

| Ảnh | Ngày | Nội dung |
|---|---|---|
| [01](week-4/01-kiem-thu-tong-the.png) | 31/12 | Kiểm thử tổng thể trên client (03:28 UTC): chặn đúng 8/8 (blocklist, threat-feed, TC7, policy, tên miền độc hại thật), chặn nhầm 0/11 (tên miền phổ biến + dịch vụ AWS); độ trễ khi đã có cache 0 ms cả qua dns-fw lẫn Amazon DNS, tên chưa có cache qua dns-fw 10 ms |
| [02](week-4/02-benchmark.png) | 31/12 | Benchmark (03:29 UTC): 2000 truy vấn, 20 luồng trong 15,0 giây = 133 truy vấn/giây, sau đó 20/20 truy vấn thử vẫn trả lời. Con số bị giới hạn bởi client t3.micro (mỗi truy vấn chạy một tiến trình `dig`), chưa phải giới hạn của dns-fw |
| [03a](week-4/03a-tc9-khong-tu-khoi-phuc.png) | 31/12 | TC9 trước khi sửa (03:31:04 UTC): systemd `Restart=no`, kill -9 Unbound thì sau 30 giây vẫn không tự chạy lại, client mất DNS (fail-closed); script tự `systemctl start` lại |
| [03b](week-4/03b-tc9-tu-khoi-phuc.png) | 31/12 | TC9 sau khi sửa (03:32:27 UTC): thêm drop-in systemd `Restart=on-failure`, `RestartSec=2`; kill -9 Unbound thì tự khôi phục sau 2,6 giây |
| [04a](week-4/04a-tao-dashboard.png) | 31/12 | Tạo CloudWatch dashboard `dnsfw-dashboard` bằng `16_create_dashboard.sh` trong CloudShell (không lỗi kiểm tra); client đang tạo truy vấn thử |
| [04b](week-4/04b-dashboard.png) | 31/12 | Dashboard `dnsfw-dashboard` (3 giờ gần nhất): biểu đồ truy vấn bị chặn vọt lên khoảng 600/phút lúc benchmark 03:29 UTC; alarm `dnsfw-blocked-queries`; số lần áp dụng theo 5 zone RPZ; 20 dòng log `rpz: applied` mới nhất (facebook.com → policy) |
| [05a](week-4/05a-athena-khong-loc-dt.png) | 31/12 | `sql/06` câu A, không lọc `dt`: 5139 truy vấn (658 BLOCK), quét 57,94 KB, chạy 674 ms |
| [05b](week-4/05b-athena-loc-dt.png) | 31/12 | `sql/06` câu B, chỉ `dt = '2026-12-22'`: 468 truy vấn, quét 14,33 KB (ít hơn khoảng 4 lần), chạy 399 ms |
| [05c](week-4/05c-athena-truy-van-bi-chan.png) | 31/12 | Athena liệt kê 20 truy vấn BLOCK mới nhất ngày 31/12 từ client 172.31.23.153: facebook.com (policy), example.org (threat-feed), example.net (blocklist), khớp giờ chạy kiểm thử 03:29–03:36 UTC |
| [06a](week-4/06a-learner-lab-da-dung.png) | 31/12 | Learner Lab: đã dùng 0,8 USD trên ngân sách 50 USD (03:42 UTC 31/12) |
| [06b](week-4/06b-billing.png) | 31/12 | Billing and Cost Management: chi phí tháng 12 tính đến 31/12 là 0,78 USD, dự báo cả tháng 0,82 USD; tháng 11 là 0 USD (các cột tháng 7–9 là chi phí cũ của tài khoản, có trước đồ án) |
| [07](week-4/07-tc8b-nftables.png) | 01/01 | TC8b (15:10 UTC): trước khi chặn, client vẫn hỏi thẳng được Amazon DNS 169.254.169.253 (NOERROR); sau khi bật nftables trên client (`17_tc8b_chan_dns_tren_client.sh apply`) cả 8.8.8.8, 1.1.1.1, 169.254.169.253 đều hết giờ, qua dns-fw vẫn chạy bình thường, bộ đếm chặn 3 gói |
