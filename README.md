# Secure AWS Network Architecture & Hybrid Connectivity

A 4-week hands-on project that designs, builds, secures and monitors a multi-layer network on AWS, from a single VPC up to hybrid connectivity, edge protection and incident response.

## Team

| Name | Role |
|------|------|
| Muhammad Haliem | Week 1: VPC Core Architecture |
| Omar Assaf | Week 2: Advanced Connectivity & Hybrid Networking |
| Basheer Tariq | Week 3: Edge Security, WAF, DDoS & Content Delivery |
| Abdullah Abdelrehim | Week 4: Network Monitoring, Detection & IR |
| Mustafa Rezk | Project Lead, Documentation, Architecture Diagrams & Final Report |

## Project Overview

| Week | Topic | Folder |
|------|-------|--------|
| 1 | VPC Core Architecture | [`week1-vpc/`](./week1-vpc) |
| 2 | Advanced Connectivity & Hybrid Networking | [`week2-connectivity/`](./week2-connectivity) |
| 3 | Edge Security, WAF, DDoS & Content Delivery | [`week3-edge/`](./week3-edge) |
| 4 | Network Monitoring, Detection & Incident Response | [`week4-monitoring/`](./week4-monitoring) |
| - | Final secure network report | [`final-report/`](./final-report) |

## Week 1: VPC Core Architecture

**Scope:** VPC with public/private subnets, route tables, Internet Gateway, NAT Gateway, SSM access, EC2, ALB, RDS, Security Groups, NACLs, least privilege.

**Deliverables:**
- [x] VPC design and subnet/CIDR plan
- [x] EC2 / ALB / RDS deployment
- [x] Security Group and NACL rules
- [x] Architecture diagram
- [x] Connectivity test results

## Week 2: Advanced Connectivity & Hybrid Networking

**Scope:** VPC peering, VPC endpoints, AWS PrivateLink, Transit Gateway, Site-to-Site VPN, Client VPN, Direct Connect concepts, routing and segmentation tests.

**Deliverables:**
- [x] Hub-and-spoke / TGW diagram
- [x] Peering and endpoint setup
- [x] VPN configuration
- [x] Route table documentation
- [x] Hybrid connectivity test report

## Week 3: Edge Security, WAF, DDoS & Content Delivery

**Scope:** CloudFront with S3 origin, AWS WAF rules, Shield concepts, Firewall Manager, Route 53, Global Accelerator comparison, edge protection tests.

**Deliverables:**
- [x] CloudFront + S3 lab
- [x] WAF rule set
- [x] DDoS mitigation plan
- [x] Edge architecture
- [x] Route 53 / health check design

## Week 4: Network Monitoring, Detection & IR

**Scope:** VPC Flow Logs, Traffic Mirroring, CloudWatch, Athena log analysis, compromised-instance simulation, isolation, SG changes, snapshots and evidence collection.

**Deliverables:**
- [x] Flow log queries
- [x] Detection use cases
- [x] Compromised-instance IR runbook
- [x] Evidence collection notes
- [x] Final secure network report

## Repository Structure

```
secure-aws-network-arch/
├── README.md
├── .gitignore
├── week1-vpc/
├── week2-connectivity/
├── week3-edge/
├── week4-monitoring/
└── final-report/
```

Each week folder contains:
- `diagrams/` : architecture diagrams
- `screenshots/` : proof of configuration and test results
- `docs/` : CIDR plans, rule tables, test reports
- `iac/` : optional CLI scripts / CloudFormation / Terraform (no secrets)

## Tools & Services

AWS VPC, EC2, ALB, RDS, Systems Manager (SSM), Transit Gateway, VPN, PrivateLink, CloudFront, S3, WAF, Shield, Route 53, CloudWatch, VPC Flow Logs, Athena.

## Security Notice

This repository must **never** contain AWS access keys, secret keys, passwords, `.pem` files, or real account IDs. Redact them from screenshots before committing.

## Contribution Workflow

1. Create a branch: `git checkout -b week1-yourname`
2. Commit your work with a clear message
3. Push and open a Pull Request
4. Another teammate reviews, then merges into `main`

## License

Educational project. Add a license here if required by the initiative.
