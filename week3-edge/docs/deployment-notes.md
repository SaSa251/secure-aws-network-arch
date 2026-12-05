# Week 3 | Deployment Notes

The lab used the AWS console. S3 was deployed in Frankfurt (`eu-central-1`). CloudFront and its associated WAF web ACL use global scope.

## Build order

1. Create a private S3 bucket and upload `index.html` and `waf-test.html`. Keep S3 Block Public Access enabled. [Upload evidence](../screenshots/01-s3-objects.png)
2. Create a CloudFront distribution with the S3 bucket as an origin. Grant CloudFront origin access through Origin Access Control (OAC). The bucket policy permits object reads by the CloudFront service principal and scopes that access to the distribution. [CloudFront configuration](../screenshots/02-cloudfront-origin.png) · [AWS OAC policy guidance](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)
3. Enable AWS WAF security protections. Verify that the main and test pages load through CloudFront. Attempt direct S3 access to verify the origin restriction. [Test results](test-results.md)
4. Add `block-waf-test` to the existing web ACL. Repeat both CloudFront requests to check that the block applies only to the chosen path. [Rule set](waf-rules.md)
5. Create a Route 53 HTTPS health check against the distribution's default hostname and `/index.html`. Confirm that regional checkers receive HTTP 200. [Health check settings](../screenshots/11-route53-configuration.png) · [Health check results](../screenshots/09-route53-healthy.png)

## Recorded settings

| Component | Setting |
|---|---|
| S3 origin | `depi-week3`, Frankfurt, private bucket |
| CloudFront | `depi-week3-edge`, default CloudFront hostname, pay-as-you-go |
| Origin authorization | Origin Access Control and distribution-scoped bucket policy |
| AWS WAF | CloudFront global web ACL with three managed rule groups and one custom rule |
| Route 53 | `depi-week3-cloudfront-health`, HTTPS on port 443, `/index.html`, 30-second interval, failure threshold 3, SNI enabled |

The lab used the default distribution hostname. The custom-domain DNS alias and ACM certificate are proposed. The report records the account access screens that prevented a Global Accelerator or Firewall Manager deployment. [Account access limitations](README.md#account-access-limitations)

## CloudFormation reproduction

[Deployment guide](../iac/README.md) · [Frankfurt S3 template](../iac/origin.yaml) · [Edge and health check template](../iac/edge.yaml)
