# Week 3 | AWS WAF Rule Set

The final CloudFront-scoped web ACL listed four entries in this order. The screenshot shows the managed groups and their capacity. Per-rule overrides inside those groups are unverified.

| Order | Rule or managed group | Purpose or match | WCU |
|---|---|---|---:|
| 1 | `AWSManagedRulesAmazonIpReputationList` | IP reputation controls | 25 |
| 2 | `AWSManagedRulesCommonRuleSet` | Baseline web-request protections | 700 |
| 3 | `AWSManagedRulesKnownBadInputsRuleSet` | Detects known bad inputs | 200 |
| 4 | `block-waf-test` | Block when the URI path exactly matches `/waf-test.html`. Text transformation is `None`. | 2 |

[Final rule list](../screenshots/13-waf-final-rules.png) · [Exact-match rule configuration](../screenshots/05-waf-rule.png)

The test page loaded before the rule was applied and returned HTTP 403 afterward. The main page continued to load through the same distribution. This verifies enforcement of the custom rule and continued access to the main page. The managed rules were outside the scope of this test. [Test cases T2–T4](test-results.md)
