-- Tỉ lệ NXDOMAIN và TXT theo ngày và máy nguồn (TC6 DGA/tunneling so với TC1 lưu lượng nền).
-- Chạy trên toàn bộ các ngày, không cần sửa ngày (log nhỏ nên quét toàn bộ vẫn chỉ vài chục KB).
SELECT dt, srcaddr, COUNT(*) AS total,
       count_if(rcode = 'NXDOMAIN') AS nxdomain,
       count_if(query_type = 'TXT') AS txt,
       ROUND(100.0 * count_if(rcode = 'NXDOMAIN') / COUNT(*), 1) AS nx_pct,
       ROUND(100.0 * count_if(query_type = 'TXT') / COUNT(*), 1) AS txt_pct
FROM dnslogs.query_logs
WHERE event = 'reply'
GROUP BY dt, srcaddr ORDER BY dt, nx_pct DESC;
