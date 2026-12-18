-- Tỉ lệ NXDOMAIN và TXT theo máy nguồn. Dùng ở tuần 3 (TC6 mô phỏng DGA/tunneling), chưa chạy.
-- Lọc theo dt để Athena chỉ đọc phân vùng cần thiết (giảm Data scanned). Đổi ngày cho đúng ngày chạy.
SELECT srcaddr, COUNT(*) AS total,
       count_if(rcode = 'NXDOMAIN') AS nxdomain,
       ROUND(100.0 * count_if(rcode = 'NXDOMAIN') / COUNT(*), 1) AS nx_pct,
       ROUND(100.0 * count_if(query_type = 'TXT') / COUNT(*), 1) AS txt_pct
FROM dnslogs.query_logs
WHERE dt >= '2026-12-12' AND event = 'reply'
GROUP BY srcaddr ORDER BY nx_pct DESC;
