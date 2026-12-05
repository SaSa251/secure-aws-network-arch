# Reproduce the Week 3 edge lab

These templates reconstruct the console deployment from the Week 3 report. Deploy them into the same AWS account using two regional stacks. The S3 stack belongs in Frankfurt. The CloudFront-scoped WAF web ACL belongs in US East (N. Virginia). CloudFront and Route 53 serve globally.

## Deployment in the AWS console

1. In CloudFormation in Frankfurt (`eu-central-1`), create a standard stack named `week3-origin-lab` using `origin.yaml`. Leave DistributionId blank. From Outputs, copy BucketName and OriginDomain.
2. Open the new bucket and upload both HTML files from `site/` to its root. Keep public access blocked.
3. In CloudFormation in N. Virginia (`us-east-1`), create a standard stack named `week3-edge-lab` using `edge.yaml`. Paste OriginDomain. Set BlockTestPath to **false** to reproduce the before-and-after test, or leave **true** to deploy the final rule set immediately. Copy DistributionId and DomainName from Outputs.
4. Return to the Frankfurt stack, choose Update, use the existing template, and enter DistributionId from step 3. This grants only that distribution permission to read the objects. Before this update completes, an origin fetch may return 403. Allow cached errors to expire before testing.
5. Visit `https://<DomainName>/index.html` and `https://<DomainName>/waf-test.html`. With BlockTestPath false both pages should load. Opening the direct S3 object URL anonymously should return AccessDenied.
6. Update the N. Virginia stack with the existing template and set BlockTestPath to **true**. Keep the same OriginDomain. After propagation, verify that the test page returns HTTP 403 and the main page still loads. In Route 53, inspect the health checker observations for HTTP 200 on the main page.

## Scope and assumptions

This creates a new bucket, distribution and web ACL. It does not import the team's running resources. The two pages recreate the lab content. For settings absent from the screenshots the template uses AWS managed group defaults, the managed CachingOptimized policy, and HTTP-to-HTTPS redirection. WAF metrics and sampled requests are enabled. The Route 53 check uses the generated CloudFront hostname.

Shield Standard applies automatically. The custom DNS alias was a design item. Account access blocked Global Accelerator and Firewall Manager. The existing ALB was inspected only. No additional billable resources for those designs are provisioned. No custom CloudWatch alarm or request logging destination was recorded.

## Cleanup after a separate test deployment

These stacks can incur CloudFront, WAF, S3 and Route 53 charges. To remove this reproduction, delete the N. Virginia edge stack, wait for deletion to finish, empty only the generated lab bucket, then delete the Frankfurt origin stack. Objects uploaded through S3 must be removed before CloudFormation can delete the bucket.
