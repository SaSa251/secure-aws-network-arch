# Week 4 | Network Monitoring, Detection & Incident Response

Executed on AWS in `eu-central-1` by Abdullah Abdelrehim. Start with [docs/final-report.md](docs/final-report.md).

| Folder | Content |
|---|---|
| `docs/` | Final report, project summary, CloudWatch Logs Insights queries, incident response runbook |
| `iac/` | Athena SQL files and Logs Insights query files |
| `screenshots/` | 20 numbered screenshots (map below) |

## Screenshot map

| # | Shows |
|---|---|
| 1, 3 | VPC Flow Logs (CloudWatch Logs destination), status Active |
| 2, 7 | HTTPS test from the source EC2 returning HTTP/2 200 |
| 4 | Flow log events in `/aws/vpc/week4-flowlogs` |
| 5, 6 | Traffic mirror session and target created |
| 8 | Target security group: TCP 443 and UDP 4789 inbound |
| 9, 10 | Traffic mirror session details (source ENI, target, VNI, filter) |
| 11, 13 | S3 bucket `week4-vpc-flowlogs-2026-euc1` |
| 12 | CloudWatch Logs export task, completed |
| 14 | Logs Insights: recent REJECT records |
| 15 | Logs Insights: recent ACCEPT records |
| 16 | Logs Insights: possible port-scan indicator (sources by unique ports) |
| 17 | Source instance `app-server-a` (no public IPv4) |
| 18, 19 | EBS evidence snapshot `Week4-IR-Evidence-Snapshot` (Pending when captured) |
| 20 | `Week4-IR-Isolation-SG` (0 inbound rules, 1 outbound rule still present) |

Not verified: Athena queries, Traffic Mirroring packet reception on the target, and attachment of the isolation group to the instance.
