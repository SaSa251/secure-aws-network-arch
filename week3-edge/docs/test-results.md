# Week 3 | Edge Protection Test Results

The lab compared the same CloudFront test URL before and after adding the custom WAF rule. It also checked the main page, direct origin access, and the Route 53 HTTPS probe.

| ID | Action | Expected | Observed | Status and evidence |
|---|---|---|---|---|
| T1 | Open the direct S3 object URL for `index.html` without AWS credentials. | S3 denies access. | S3 returned `AccessDenied`. | Pass. [Origin response](../screenshots/08-s3-access-denied.png) |
| T2 | Open CloudFront `/waf-test.html` before adding the custom rule. | The HTML page renders. | The test page loaded. | Pass. [Before the block](../screenshots/04-test-path-before.png) |
| T3 | Open the same CloudFront URL after applying the rule. | The request receives HTTP 403. | CloudFront displayed HTTP 403 and “Request blocked.” | Pass. [Blocked response](../screenshots/06-test-path-blocked.png) |
| T4 | Open CloudFront `/index.html` after applying the rule. | The HTML page still renders. | The main page loaded. | Pass. [Main page after the block](../screenshots/07-index-available.png) |
| T5 | Inspect the Route 53 HTTPS health check against CloudFront `/index.html`. | The endpoint is healthy and probes receive HTTP 200. | The check showed Healthy and multiple regional probes reported HTTP 200. | Pass. [Regional probe results](../screenshots/09-route53-healthy.png) |

T1 and T4 demonstrate the intended access path for the tested object. T2 through T4 show that the exact-match WAF rule blocks the chosen path while preserving the main page. T5 verifies viewer-facing HTTPS availability at the time of the check. A cached CloudFront response can succeed while the origin is unavailable.

The lab tested path blocking, origin access, and endpoint health. DDoS response and custom-domain failover are design work. [Mitigation and DNS design](README.md)
