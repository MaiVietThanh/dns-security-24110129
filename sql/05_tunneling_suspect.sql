-- Dấu hiệu nghi vấn DNS tunneling (nhiều subdomain khác nhau, tên dài trong 10 phút). Dùng ở tuần 3, chưa chạy.
-- Lọc theo dt để Athena chỉ đọc phân vùng cần thiết (giảm Data scanned). Đổi ngày cho đúng ngày chạy.
WITH q AS (
  SELECT srcaddr, query_name,
         from_unixtime(floor(to_unixtime(from_iso8601_timestamp(query_timestamp)) / 600) * 600)
           AS window_10m,
         regexp_extract(query_name, '^(.+)\.([^.]+\.[^.]+)\.$', 1) AS sub,
         regexp_extract(query_name, '^(.+)\.([^.]+\.[^.]+)\.$', 2) AS parent
  FROM dnslogs.query_logs
  WHERE dt >= '2026-12-12' AND event = 'reply'
)
SELECT window_10m, srcaddr, parent,
       COUNT(*) AS queries, COUNT(DISTINCT sub) AS unique_subs,
       ROUND(AVG(length(query_name)), 1) AS avg_len
FROM q
WHERE parent IS NOT NULL
GROUP BY window_10m, srcaddr, parent
HAVING COUNT(DISTINCT sub) > 100 AND AVG(length(query_name)) > 50
ORDER BY unique_subs DESC;
