# Week 3 • Edge Security and Content Delivery

## CloudFront and S3 lab

CloudFront distribution `depi-week3-edge` serves two test pages from the S3 bucket `depi-week3` in Europe (Frankfurt), `eu-central-1`. S3 Block Public Access stays enabled. CloudFront uses Origin Access Control (OAC) to sign requests to the S3 REST origin. The S3 bucket policy grants object reads to this distribution.

The lab uses the CloudFront-provided HTTPS hostname and pay-as-you-go billing. AWS WAF is attached in the CloudFront global scope. The optional Layer 7 DDoS protection was left off.

[Edge architecture diagram](../diagrams/edge-architecture.png) · [AWS guide to S3 origin access](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)

## AWS WAF rule set

The global web ACL initially contained three baseline rules. The console capture shows their count. Individual baseline names and overrides are unavailable. The lab added `block-waf-test` with action Block, field URI path, exact match `/waf-test.html`, and text transformation None.

## Deployment and test evidence

| Evidence | Observation |
|---|---|
| [01-s3-objects](../screenshots/01-s3-objects.png) | Both HTML uploads succeeded in the lab bucket. |
| [02-cloudfront-origin](../screenshots/02-cloudfront-origin.png) | The review shows the Frankfurt S3 origin, CloudFront access granted, and WAF security enabled. |
| [03-waf-baseline](../screenshots/03-waf-baseline.png) | The global web ACL listed three rules before the custom rule. |
| [04-test-path-before](../screenshots/04-test-path-before.png) | CloudFront served the test path before the block. |
| [05-waf-rule](../screenshots/05-waf-rule.png) | The rule matches the exact test path and blocks it. |
| [06-test-path-blocked](../screenshots/06-test-path-blocked.png) | The same test URL returned HTTP 403 after the rule change. |
| [07-index-available](../screenshots/07-index-available.png) | The index page still loaded after the test path was blocked. |
| [08-s3-access-denied](../screenshots/08-s3-access-denied.png) | The direct S3 object URL returned AccessDenied. |
| [09-route53-healthy](../screenshots/09-route53-healthy.png) | The HTTPS check shows Healthy and multiple regional checkers received HTTP 200. |
| [10-account-access](../screenshots/10-account-access.png) | The Global Accelerator attempt reached the account setup screen. The operator reported the same outcome for Firewall Manager. |

## DDoS mitigation plan

- **Network and transport layers.** AWS Shield Standard provides automatic protection against common Layer 3 and Layer 4 DDoS events. CloudFront caches eligible static responses at edge locations, reducing traffic to S3.
- **Application layer.** Keep the WAF baseline rules. If production traffic warrants it, set a rate-based rule on the affected path, start in Count mode, and tune the threshold against normal traffic before enabling Block. Treat the lab's exact-path rule as proof that WAF can enforce a policy.
- **Detect and respond.** Track CloudFront request volume and error rates alongside WAF allowed and blocked requests. Check sampled requests during a spike, identify affected paths, apply a scoped mitigation, and verify that the normal page still works. Record the timeline and remove temporary rules after recovery.
- **Escalate when justified.** Evaluate Shield Advanced for business-critical endpoints that need advanced DDoS mitigation and response support. Use Firewall Manager in AWS Organizations to enforce a shared WAF policy across in-scope accounts and distributions. Shield Advanced and Firewall Manager are design considerations for this lab.

[AWS Shield Standard](https://docs.aws.amazon.com/waf/latest/developerguide/ddos-standard-summary.html) · [AWS Firewall Manager](https://docs.aws.amazon.com/waf/latest/developerguide/fms-chapter.html) · [WAF rate-based rules](https://docs.aws.amazon.com/waf/latest/developerguide/waf-rule-statement-type-rate-based.html)

## Route 53 and health check design

| Item | Proposed setting |
|---|---|
| DNS | Public hosted zone with an alias A record for `edge.example.com` pointing to CloudFront. Add an alias AAAA record if IPv6 is enabled. |
| HTTPS | Add the hostname to CloudFront and attach a matching ACM certificate from `us-east-1`. |
| Alias target health | Set `Evaluate target health` to `No` for the CloudFront alias. |
| Independent health check | The deployed check probes the CloudFront hostname over HTTPS. After a custom hostname is configured, the team can monitor that hostname and add an alarm. |
| Scope | A successful probe confirms the viewer-facing path responds. A cached page can succeed during an origin outage. The single-distribution design provides monitoring. |

The custom hostname, hosted zone, and alias remain proposed. The lab deployed the public Route 53 health check `depi-week3-cloudfront-health` against `https://d1u8gg1skzoakk.cloudfront.net:443/index.html` with a 30-second interval, a failure threshold of 3, and SNI enabled. Regional probes returned HTTP 200. The [creation settings](../screenshots/11-route53-configuration.png) show the HTTPS endpoint, 30-second interval and SNI selection.

[AWS Route 53 alias and health behavior](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/traffic-policies.html) · [AWS health check settings](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-route53-healthcheck-healthcheckconfig.html)

## CloudFront compared with Global Accelerator

| Service | Role | Fit for this project |
|---|---|---|
| CloudFront | Caches HTTP and HTTPS content at edge locations. Supports a private S3 origin with OAC and attaches WAF to the distribution. | Serves the static S3 test pages and applies WAF rules at the edge. |
| Global Accelerator | Provides fixed IP addresses and routes TCP or UDP traffic over the AWS network to supported regional endpoints such as ALBs and NLBs. | Consider for an application that needs fixed entry IPs and routing to healthy regional endpoints. |

[AWS Global Accelerator](https://docs.aws.amazon.com/global-accelerator/latest/dg/introduction-how-it-works.html) · [CloudFront with S3](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/GettingStarted.SimpleDistribution.html)

## Account access limitations

| Service | Deployment result |
|---|---|
| Global Accelerator | Before attempting deployment, the team verified that the Frankfurt ALB target group had one healthy registered target, `app-server-a`, on port 80 in `eu-central-1a`. [Target health](../screenshots/12-alb-target-health.png). Opening the service redirected to the AWS account setup page. AWS listed incomplete registration and Free account plan restrictions as possible causes. The exact account condition was unconfirmed, and no accelerator was created. [Console evidence](../screenshots/10-account-access.png) |
| Firewall Manager | The lab operator reported the same account setup screen when opening Firewall Manager. No policy was created. The proposed policy uses AWS Organizations and AWS Config. |
