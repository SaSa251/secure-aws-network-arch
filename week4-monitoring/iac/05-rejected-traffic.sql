SELECT
    srcaddr,
    dstaddr,
    dstport,
    protocol,
    COUNT(*) AS attempts
FROM week4_network_monitoring.vpc_flow_logs
WHERE action = 'REJECT'
GROUP BY srcaddr, dstaddr, dstport, protocol
ORDER BY attempts DESC
LIMIT 20;
