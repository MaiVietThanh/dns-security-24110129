-- So chi phí Athena khi CÓ và KHÔNG lọc phân vùng dt (chạy lần lượt 2 câu, ghi lại Run time và Data scanned).
-- Câu A: không lọc dt -> Athena đọc toàn bộ querylogs/
SELECT COUNT(*) AS total, count_if(firewall_rule_action = 'BLOCK') AS blocked
FROM dnslogs.query_logs;

-- Câu B: chỉ đọc một ngày (partition projection) -> dữ liệu quét ít hơn
SELECT COUNT(*) AS total, count_if(firewall_rule_action = 'BLOCK') AS blocked
FROM dnslogs.query_logs
WHERE dt = '2026-12-22';
