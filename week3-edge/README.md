# Week 3 | Edge Security and Content Delivery

Week 3 deployed CloudFront and AWS WAF in front of a private S3 origin in Frankfurt. The lab verified that CloudFront served the main page, direct S3 access returned `AccessDenied`, and a WAF rule changed the test path from accessible to HTTP 403. A Route 53 HTTPS health check received HTTP 200 from CloudFront.

![Week 3 edge architecture](diagrams/edge-architecture.png)

## Deliverables

| Requirement | Report |
|---|---|
| CloudFront and S3 lab | [Deployment notes and configuration](docs/deployment-notes.md) |
| AWS WAF rule set | [Managed groups, custom rule, and verification](docs/waf-rules.md) |
| Edge architecture | [Architecture diagram](diagrams/edge-architecture.png) |
| Route 53 and health check design | [Deployed monitoring and proposed DNS](docs/README.md#route-53-and-health-check-design) |
| DDoS mitigation plan | [Shield, WAF, and response plan](docs/README.md#ddos-mitigation-plan) |
| Edge protection tests | [Test matrix and interpretations](docs/test-results.md) |
| Global Accelerator and Firewall Manager | [Comparison and deployment limitations](docs/README.md#cloudfront-compared-with-global-accelerator) |

[Read the full Week 3 report](docs/README.md)

## Reproduce the lab

The original deployment and tests used the AWS console. The [CloudFormation guide](iac/README.md) recreates the architecture with a Frankfurt origin stack and a US East (N. Virginia) edge stack. The guide includes both HTML files and the before-and-after WAF test. These templates have been checked locally. A live stack deployment is unverified.
