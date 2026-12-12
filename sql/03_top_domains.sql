-- BẢN NHÁP (tuần 1) - truy vấn dự kiến, chưa chạy trên dữ liệu thật.
SELECT query_name, COUNT(*) AS queries
FROM dnslogs.query_logs
WHERE dt = '2026-12-15' AND event = 'reply'
GROUP BY query_name ORDER BY queries DESC LIMIT 20;
