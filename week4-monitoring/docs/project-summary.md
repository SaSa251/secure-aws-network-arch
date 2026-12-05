# Project Summary and Implementation Record

## Objective
Build an AWS network-monitoring and incident-response workflow using VPC Flow Logs, CloudWatch Logs Insights, Traffic Mirroring, S3, Athena, and a documented incident response process.

## Region and infrastructure
- AWS Region: `eu-central-1` (Frankfurt)
- Source VPC: `vpc-0a8941deac92c7614` (`10.0.0.0/16`)
- Target VPC: `vpc-025b265e4e2804d7f` (`10.1.0.0/16`)
- VPC peering: `pcx-0d73027ed0a343bd7`
- Source EC2 / ENI: `i-0a739c8b21685a527` / `eni-097780aac59d3d8fb`, private IP `10.0.11.187`
- Target EC2 / ENI: `i-0f55efc24eda79ea9` / `eni-04f94f869547c4d9d`, private IP `10.1.1.10`
- Additional EC2 noted in the environment: `i-077a2fcb43af0139e`, private IP `10.2.1.10`, in VPC `vpc-0165bb0d1ed2f1b4d`

## Implemented components

### VPC Flow Logs and CloudWatch
- Existing VPC Flow Log `fl-0af53603848fca08e` retained.
- Traffic type: All; aggregation: 1 minute.
- CloudWatch log group: `/aws/vpc/week4-flowlogs`.
- Delivery was observed as successful and log records were available.
- HTTPS test from source EC2 returned HTTP/2 200.

### Traffic Mirroring
- Filter: `week4-traffic-mirror-filter`; inbound/outbound TCP accept rules.
- Target: `tmt-0873033348e8fe71f`; target ENI `eni-04f94f869547c4d9d`.
- Session: `tms-09f8eb6364060c3e6`; source ENI `eni-097780aac59d3d8fb`.
- UDP 4789 target security-group rule scoped to source `10.0.11.187/32`.
- Packet reception on a listening target capture process was not verified; do not claim end-to-end packet capture.

### S3 and Athena
- Dedicated bucket: `week4-vpc-flowlogs-2026-euc1`.
- A direct-to-S3 VPC Flow Log named `week4-flowlogs-s3` was created and reported Active.
- A compressed `.log.gz` Flow Logs object was confirmed at:

```text
s3://week4-vpc-flowlogs-2026-euc1/week4-direct-flowlogs/AWSLogs/<ACCOUNT-ID>/vpcflowlogs/eu-central-1/2026/12/05/<ACCOUNT-ID>_vpcflowlogs_eu-central-1_fl-09a34430448ab3164_20261205T0605Z_56700e4b.log.gz
```

- This confirms direct Flow Logs delivery to S3.
- The earlier CloudWatch export task completed, but its data objects were not confirmed. The direct S3 delivery is the verified path.
- Athena database/table/query completion is not confirmed in the available project record. The SQL files in this repository are the next steps.

### Detection
CloudWatch Logs Insights queries were used to inspect REJECT and ACCEPT traffic. A possible port-scan heuristic grouped rejected records by source IP and flagged sources reaching at least five distinct destination ports. This is an indicator for investigation, not proof of malicious activity.

### Incident response
A runbook was prepared for triage, evidence preservation, containment, investigation, eradication, recovery, and monitoring. The source EC2 was used as a simulated affected resource; no real compromise is asserted. Snapshot existence and actual isolation-group attachment require verification before being reported as completed actions.

## Validation summary
| Workstream | Evidence/status |
|---|---|
| Flow Logs to CloudWatch | Configured; delivery and records observed |
| CloudWatch detection | REJECT and possible port-scan queries returned results |
| Traffic Mirroring | Filter, target, session configured; packet reception unverified |
| Direct Flow Logs to S3 | Active; `.log.gz` object confirmed |
| CloudWatch export to S3 | Export task completed; object delivery not confirmed |
| Athena | Database/table/query completion not confirmed |
| Incident response | Runbook documented; live isolation/snapshot state must be verified |
