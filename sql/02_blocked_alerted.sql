-- Truy vấn bị RPZ xử lý (BLOCK/ALERT/ALLOW theo zone). Đã chạy 17/12/2026, xem evidence/week-2/18.
-- Lọc theo dt để Athena chỉ đọc phân vùng cần thiết (giảm Data scanned). Đổi ngày cho đúng ngày chạy.
SELECT firewall_rule_action, firewall_domain_list_id, query_name, srcaddr,
       COUNT(*) AS hits
FROM dnslogs.query_logs
WHERE dt >= '2026-12-12' AND event = 'rpz_applied'
GROUP BY 1, 2, 3, 4
ORDER BY hits DESC
LIMIT 25;
