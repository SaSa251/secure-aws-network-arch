SELECT
    action,
    COUNT(*) AS total_records,
    SUM(bytes) AS total_bytes
FROM week4_network_monitoring.vpc_flow_logs
GROUP BY action
ORDER BY total_records DESC;
