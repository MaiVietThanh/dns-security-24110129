-- BẢN NHÁP (tuần 1) - truy vấn dự kiến, chưa chạy trên dữ liệu thật.
SELECT firewall_rule_action, firewall_domain_list_id, query_name, srcaddr,
       COUNT(*) AS hits
FROM dnslogs.query_logs
WHERE dt = '2026-12-15' AND firewall_rule_action IS NOT NULL
GROUP BY 1, 2, 3, 4
ORDER BY hits DESC
LIMIT 25;
