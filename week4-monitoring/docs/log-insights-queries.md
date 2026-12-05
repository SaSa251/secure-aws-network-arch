# CloudWatch Logs Insights Queries

Select the log group `/aws/vpc/week4-flowlogs` and an appropriate time range.

## Recent rejected traffic

```sql
fields @timestamp, @message
| filter @message like /REJECT/
| sort @timestamp desc
| limit 50
```

## Recent accepted traffic

```sql
fields @timestamp, @message
| filter @message like /ACCEPT/
| sort @timestamp desc
| limit 50
```

## Possible port-scanning indicator

```sql
fields @timestamp, @message
| filter @message like /REJECT/
| parse @message "* * * * * * * * * * * * * *" as version, account, eni, sourceIP, destinationIP, sourcePort, destinationPort, protocol, packets, bytes, startTime, endTime, action, logStatus
| stats count(*) as attempts, count_distinct(destinationPort) as uniquePorts by sourceIP
| filter uniquePorts >= 5
| sort attempts desc
```

This is a heuristic indicator for analyst review, not proof of a scan or compromise. The parse assumes the default 14-field Flow Logs format.
