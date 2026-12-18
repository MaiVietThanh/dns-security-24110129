-- Top tên miền được hỏi. Đã chạy 17/12/2026, xem evidence/week-2/19.
-- Lọc theo dt để Athena chỉ đọc phân vùng cần thiết (giảm Data scanned). Đổi ngày cho đúng ngày chạy.
SELECT query_name, COUNT(*) AS queries
FROM dnslogs.query_logs
WHERE dt >= '2026-12-12' AND event = 'reply'
GROUP BY query_name ORDER BY queries DESC LIMIT 20;
