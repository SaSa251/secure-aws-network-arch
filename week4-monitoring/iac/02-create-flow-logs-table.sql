CREATE EXTERNAL TABLE IF NOT EXISTS week4_network_monitoring.vpc_flow_logs (
    version INT,
    account_id STRING,
    interface_id STRING,
    srcaddr STRING,
    dstaddr STRING,
    srcport INT,
    dstport INT,
    protocol BIGINT,
    packets BIGINT,
    bytes BIGINT,
    start_time BIGINT,
    end_time BIGINT,
    action STRING,
    log_status STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ' '
LOCATION 's3://week4-vpc-flowlogs-2026-euc1/week4-direct-flowlogs/AWSLogs/548088752740/vpcflowlogs/eu-central-1/'
TBLPROPERTIES ('skip.header.line.count'='0');
