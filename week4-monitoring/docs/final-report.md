# AWS Week 4 Final Project Report
## Network Monitoring, Detection, Traffic Mirroring & Incident Response

**Region:** Europe (Frankfurt), `eu-central-1`  
**Project date:** 5 December 2026

## 1. Executive summary

This project established AWS network visibility using VPC Flow Logs and CloudWatch Logs Insights, configured Traffic Mirroring between two VPCs, delivered Flow Logs directly to S3, and documented a simulated incident-response workflow. CloudWatch detection queries returned rejected-traffic and possible port-scanning results. A compressed VPC Flow Logs object was subsequently confirmed in the dedicated S3 bucket through the direct-to-S3 Flow Log.

Two important validations remain outstanding: Athena database/table/query execution has not yet been confirmed, and Traffic Mirroring packet reception on the target host was not verified. The incident response procedure is a simulation on the source instance. An evidence snapshot (`snap-08abc4e65ca6f8300`, shown as Pending when captured) and an isolation security group (`Week4-IR-Isolation-SG`) were created, but the isolation group was not shown attached to the instance (see screenshots 18 to 20).

## 2. Objectives

- Collect network metadata with VPC Flow Logs.
- Investigate accepted and rejected traffic in CloudWatch Logs Insights.
- Configure Traffic Mirroring from a source ENI to a target ENI.
- Deliver Flow Logs to S3 and prepare Athena analysis.
- Document detection use cases and an incident response runbook.

## 3. Environment

| Resource | Identifier / value | Purpose |
|---|---|---|
| Region | `eu-central-1` | Deployment region |
| Source VPC | `vpc-0a8941deac92c7614` (`10.0.0.0/16`) | Source instance |
| Target VPC | `vpc-025b265e4e2804d7f` (`10.1.0.0/16`) | Mirror receiver |
| VPC peering | `pcx-0d73027ed0a343bd7` | Connectivity between VPCs |
| Source EC2 | `i-0a739c8b21685a527` / `10.0.11.187` | Traffic source |
| Source ENI | `eni-097780aac59d3d8fb` | Mirror source interface |
| Target EC2 | `i-0f55efc24eda79ea9` / `10.1.1.10` | Mirror receiver host |
| Target ENI | `eni-04f94f869547c4d9d` | Mirror target interface |
| Additional EC2 | `i-077a2fcb43af0139e` / `10.2.1.10` | Additional project instance in VPC `vpc-0165bb0d1ed2f1b4d` |
| Existing Flow Log | `fl-0af53603848fca08e` | CloudWatch Flow Logs |
| CloudWatch log group | `/aws/vpc/week4-flowlogs` | Log destination |
| S3 bucket | `week4-vpc-flowlogs-2026-euc1` | Direct Flow Logs delivery |

## 4. Implementation and results

### 4.1 VPC Flow Logs and CloudWatch

The existing VPC Flow Log was retained rather than replaced. It was configured for all traffic with a one-minute aggregation interval and CloudWatch Logs destination. Its status was observed as Active with successful delivery. Records were visible in `/aws/vpc/week4-flowlogs`. An HTTPS test from the source EC2 using `curl -I https://www.google.com` returned HTTP/2 200.

### 4.2 Traffic Mirroring

| Component | Configured value |
|---|---|
| Mirror filter | `week4-traffic-mirror-filter` |
| Filter rules | Inbound/outbound rule 100; TCP; `0.0.0.0/0` to `0.0.0.0/0`; Accept |
| Mirror target | `tmt-0873033348e8fe71f` |
| Target ENI | `eni-04f94f869547c4d9d` |
| Mirror session | `tms-09f8eb6364060c3e6` |
| Source ENI | `eni-097780aac59d3d8fb` |
| Session number | 1 |
| Packet length | 65535 bytes |
| Virtual network ID | 9642693 |
| VXLAN UDP port | 4789 |

A UDP 4789 inbound rule was added to target security group `sg-0ef6e4709ec57149b`, scoped to source `10.0.11.187/32`. A source-side network ACL egress allow rule for UDP 4789 to `10.1.1.10/32` was also added. The target host could not be accessed for packet capture, so receipt by a listening capture process was not proven. The configuration must not be described as verified end-to-end packet capture.

### 4.3 S3 delivery and Athena

A dedicated bucket, `week4-vpc-flowlogs-2026-euc1`, was created in `eu-central-1`. The earlier CloudWatch Logs export task completed, but its actual data objects were not confirmed during that export attempt. A separate direct-to-S3 VPC Flow Log named `week4-flowlogs-s3` was then created and reported Active.

A compressed Flow Logs object was confirmed at:

```text
s3://week4-vpc-flowlogs-2026-euc1/week4-direct-flowlogs/AWSLogs/<ACCOUNT-ID>/vpcflowlogs/eu-central-1/2026/12/05/<ACCOUNT-ID>_vpcflowlogs_eu-central-1_fl-09a34430448ab3164_20261205T0605Z_56700e4b.log.gz
```

This confirms direct-to-S3 Flow Logs delivery. Athena database/table creation and a successful `SELECT` query have not yet been confirmed. The SQL files in this repository provide the next steps. Run each statement separately in Athena and set the workgroup query-result location to `s3://week4-vpc-flowlogs-2026-euc1/athena-results/` if Athena requests one.

### 4.4 Detection

The following CloudWatch Logs Insights demonstrations were run, and the user confirmed that the REJECT query and possible port-scanning query returned results:

- Recent `REJECT` records.
- Recent `ACCEPT` records.
- A heuristic grouping rejected records by source IP and counting distinct destination ports, flagging sources with at least five ports.

The port-scan query is a heuristic indicator for further investigation, not proof of malicious activity. See [`log-insights-queries.md`](log-insights-queries.md).

## 5. Incident response runbook

The simulated affected resource was source EC2 `i-0a739c8b21685a527`, private IP `10.0.11.187`, ENI `eni-097780aac59d3d8fb`, in `eu-central-1`. The scenario is a training exercise; no actual compromise is asserted.

1. **Detect and triage:** review Flow Logs, note timestamps/timezone, IPs, ports, protocol, action, ENI, and map the IP to the EC2 instance.
2. **Preserve evidence:** capture instance/network metadata, preserve relevant logs, and create EBS snapshots only with owner authorization. Record snapshot and volume IDs.
3. **Contain:** obtain approval before modifying shared resources. Use a restrictive isolation security group only after confirming the correct ENI and assessing loss of management/forensic connectivity.
4. **Investigate:** examine host logs, processes, persistence, credentials, and network connections using authorized methods.
5. **Eradicate and recover:** rotate exposed credentials, rebuild from a trusted image or clean backup, patch, and restore validated data.
6. **Validate and monitor:** verify application and management connectivity, monitor network/host telemetry, and document closure.

A security group with no inbound/outbound rules can block management and forensic access. Do not claim isolation unless attachment and resulting behavior were verified. See [`runbook.md`](runbook.md).

## 6. Completion status

| Workstream | Status | Remaining validation |
|---|---|---|
| VPC Flow Logs → CloudWatch | Configured and observed | Retain screenshots |
| CloudWatch detection | Queries returned results | Preserve query screenshots |
| Traffic Mirroring | Filter, target, session configured | Verify packet reception on target |
| Direct Flow Logs → S3 | `.log.gz` object confirmed | Continue monitoring delivery |
| CloudWatch export task | Completed | Original export's data objects not confirmed |
| Athena | Not confirmed complete | Create database/table; run `SELECT` and analysis |
| Incident response | Runbook documented | Verify snapshot and isolation group state; do not imply live isolation without proof |

## 7. Conclusion

The project established network visibility through VPC Flow Logs and CloudWatch, demonstrated rejected-traffic and possible port-scanning investigation, configured Traffic Mirroring, and confirmed direct Flow Logs delivery to S3. Athena analysis and end-to-end packet reception remain validation tasks. The incident response runbook documents a controlled process for detection, evidence preservation, containment, investigation, and recovery. This report intentionally distinguishes configured resources from verified outcomes.
