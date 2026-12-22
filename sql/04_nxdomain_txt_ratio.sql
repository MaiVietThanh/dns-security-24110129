-- Tỉ lệ NXDOMAIN và TXT theo ngày và máy nguồn (TC6 DGA/tunneling so với TC1 lưu lượng nền).
-- Lọc theo dt để Athena chỉ đọc phân vùng cần thiết (giảm Data scanned). Đổi ngày cho đúng ngày chạy.
SELECT dt, srcaddr, COUNT(*) AS total,
       count_if(rcode = 'NXDOMAIN') AS nxdomain,
       count_if(query_type = 'TXT') AS txt,
       ROUND(100.0 * count_if(rcode = 'NXDOMAIN') / COUNT(*), 1) AS nx_pct,
       ROUND(100.0 * count_if(query_type = 'TXT') / COUNT(*), 1) AS txt_pct
FROM dnslogs.query_logs
WHERE dt IN ('2026-12-17', '2026-12-22') AND event = 'reply'
GROUP BY dt, srcaddr ORDER BY dt, nx_pct DESC;
