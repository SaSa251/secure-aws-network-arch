# Week 3 • AWS Edge Security and Content Delivery

CloudFront served two HTML pages from a private S3 bucket in Frankfurt. After the WAF rule blocked the test path, the main page remained available. Route 53 health checkers received HTTP 200 from the main page.

[Read the Week 3 final report and test evidence](docs/README.md)

![CloudFront distribution with WAF, private S3 origin, deployed Route 53 health check, and proposed DNS alias](diagrams/edge-architecture.png)
