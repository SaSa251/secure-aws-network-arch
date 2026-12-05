# Final Report | Secure AWS Network Architecture & Hybrid Connectivity

**Region:** eu-central-1 (Frankfurt) | **Edge services:** CloudFront and WAF (global) | **Date:** 2026-12-05
**Repository:** https://github.com/SaSa251/secure-aws-network-arch

## 1. Summary

The project builds a layered, least-privilege network on AWS in four stages: a three-tier VPC, private connectivity between networks, protection at the edge, and monitoring with an incident response plan. Weeks 1 to 3 were built and tested on AWS. Week 4 was executed on AWS for Flow Logs, CloudWatch queries, Traffic Mirroring setup and an evidence snapshot, with three items not verified (Section 6). Section 6 states exactly what was verified.

## 2. Architecture overview

| Layer | Design | Details |
|---|---|---|
| Network core (Week 1) | `secure-vpc` `10.0.0.0/16`, 6 subnets over 2 AZs | Public, application and data tiers. The data tier has no internet route. |
| Connectivity (Week 2) | Peering, Transit Gateway, VPC endpoints, optional Site-to-Site VPN | Only the application tier receives the new routes. |
| Edge (Week 3) | CloudFront + private S3 origin, WAF, Route 53 health check | S3 is reachable only through CloudFront. |
| Monitoring and IR (Week 4) | Flow Logs, CloudWatch Logs Insights, Traffic Mirroring, S3 and Athena, runbook | Built on AWS; Athena and mirror capture unverified. |

Infographic (project roadmap): [secure-network-infographic.jpg](secure-network-infographic.jpg)

Diagrams: [Week 1](../week1-vpc/diagrams/week1-architecture.png), [Week 2](../week2-connectivity/diagrams/week2-architecture.png), [Week 3](../week3-edge/diagrams/edge-architecture.png).

## 3. Security controls

| Control | Where | Effect |
|---|---|---|
| Segmentation by tier | Subnets and route tables | `db-rt` has only the local route, so the database has no path to or from the internet. |
| Security groups by reference | `alb-sg`, `app-sg`, `db-sg` | Each tier accepts traffic only from the tier in front of it. The database accepts 3306 only from `app-sg`. |
| Restricted outbound | `app-sg` | Only 443 and 3306 are allowed, so a compromised instance cannot reach arbitrary ports. |
| Network ACLs | One per tier | A second, stateless layer with explicit ephemeral ports. |
| No SSH, no public IP | EC2 | Administration through Systems Manager Session Manager with an IAM role. |
| Private service access | Gateway and interface endpoints | S3 and Systems Manager traffic stays on the AWS network. |
| Private origin | S3 with Origin Access Control | Direct S3 access returned `AccessDenied`. |
| Web filtering | AWS WAF on CloudFront | Managed rule groups and a custom rule blocking `/waf-test.html` with HTTP 403. |
| Reproducibility | CloudFormation | Week 1 and Week 2 environments rebuild from templates in `iac/`. |

## 4. Results by week

### Week 1: VPC core
Built manually first, then rebuilt from `week1-vpc/iac/week1-vpc.yaml` (stack reached `CREATE_COMPLETE`). Tests passed: ALB page, NAT egress (the instance returned the NAT Elastic IP `3.66.109.223`), blocked outbound port 80, database connection and `appdb` listing, healthy target group, no public IP on the instance, and database not publicly accessible. Evidence: [test results](../week1-vpc/docs/test-results.md) and screenshots.

### Week 2: Connectivity
Documented design, route tables, peering and endpoints, and VPN configuration. The template creates a peered VPC (`10.1.0.0/16`), a Transit Gateway spoke (`10.2.0.0/16`) and endpoints for S3 and Systems Manager. Screenshots show the stack complete, the active peering, the Transit Gateway attachments and routes, the endpoints, and the curl and DNS tests. Per-test results are in [test results](../week2-connectivity/docs/test-results.md). The Site-to-Site VPN is a template option that is off by default, and a live VPN connection is not shown as verified. Direct Connect and Client VPN are covered as concepts.

### Week 3: Edge security
CloudFront serves static content from a private S3 bucket. Tests passed: direct S3 access denied, `/waf-test.html` loaded before the rule and returned 403 after it, `/index.html` stayed available, and the Route 53 HTTPS health check was healthy. Shield, Firewall Manager and Global Accelerator are covered in the DDoS plan and design notes. Global Accelerator and Firewall Manager could not be deployed because of account limits. See [Week 3 report](../week3-edge/docs/README.md).

### Week 4: Monitoring and incident response
Executed on AWS. VPC Flow Logs (all traffic, 1-minute interval) were delivered to CloudWatch Logs, and Logs Insights queries returned REJECT and ACCEPT records and a possible port-scan indicator (sources hitting at least five distinct ports). A direct-to-S3 Flow Log delivered a compressed log object to a dedicated bucket. Traffic Mirroring was configured between `secure-vpc` and the peered VPC from Week 2 (filter, target, session, UDP 4789 rules). The incident response runbook was applied as a simulation on the source instance: an EBS evidence snapshot was created and an isolation security group was prepared. Athena SQL files are provided. See [Week 4 report](../week4-monitoring/docs/final-report.md) and [screenshot map](../week4-monitoring/README.md).

**Not verified:** Athena query execution, packet reception on the mirror target, and attachment of the isolation group to the instance. The simulation asserts no real compromise.

## 5. Limitations and risks
- Single NAT Gateway and single-AZ database: a deliberate cost choice, not highly available.
- The ALB listens on HTTP only. A production design needs HTTPS with an ACM certificate.
- The account was on the AWS Free plan, which blocked some services.
- Some tests rely on Systems Manager access, which an isolation security group would cut. The runbook handles this by collecting live data first.
- Managed WAF rule groups were deployed but not individually tested.

## 6. Verification status

| Area | Built on AWS | Tested | Evidence |
|---|---|---|---|
| Week 1 VPC, EC2, ALB, RDS | Yes | Yes | Test results, screenshots |
| Week 1 template | Yes | Yes (`CREATE_COMPLETE`) | Screenshot |
| Week 2 peering, TGW, endpoints | Yes | Screenshots available, table pending | Screenshots |
| Week 2 Site-to-Site VPN | Template option only | No | n/a |
| Week 3 CloudFront, WAF, Route 53 | Yes | Yes | Test results, screenshots |
| Week 3 Global Accelerator, Firewall Manager | No | No | Design notes |
| Week 4 Flow Logs, CloudWatch queries, Traffic Mirroring config, snapshot | Yes | Queries returned results | Screenshots 1 to 19 |
| Week 4 Athena, mirror packet capture, live isolation | Partly | No | SQL files, screenshot 20 |

## 7. Cost control
NAT Gateway, ALB, RDS, Transit Gateway and VPN are billed hourly. Stacks were deleted after testing to avoid charges.

## 8. Team

| Name | Role |
|---|---|
| Muhammad Haliem | Week 1 |
| Omar Assaf | Week 2 |
| Basheer Tariq | Week 3 |
| Abdullah Abdelrehim | Week 4 |
| Mustafa Rezk | Project Lead, documentation, diagrams, final report |
