-- BẢN NHÁP (tuần 1) - truy vấn dự kiến, chưa chạy trên dữ liệu thật.
SELECT srcaddr, COUNT(*) AS total,
       count_if(rcode = 'NXDOMAIN') AS nxdomain,
       ROUND(100.0 * count_if(rcode = 'NXDOMAIN') / COUNT(*), 1) AS nx_pct,
       ROUND(100.0 * count_if(query_type = 'TXT') / COUNT(*), 1) AS txt_pct
FROM dnslogs.query_logs
WHERE dt = '2026-12-15' AND event = 'reply'
GROUP BY srcaddr ORDER BY nx_pct DESC;
