# Week 2: Hybrid Connectivity Test Report

**Date:** ____________ | **Region:** eu-central-1 | **Tester:** ____________

Tests are run from the EC2 instance `app-server-a` through AWS Systems Manager Session Manager, and from the AWS console. Status: ✅ passed, ⬜ still to run. The environment is built by the CloudFormation template `week2-connectivity.yaml` (stack `week2-connectivity`) on top of the Week 1 stack `secure-network-test`.

Fill in the **Result** column and change ⬜ to ✅ as each test is run.

## 1. Results

| # | Test | Command / action | Expected | Result | Status |
|---|------|------------------|----------|--------|--------|
| 1 | Reach `vpc-b` over VPC peering | `curl -m 5 http://10.1.1.10:443` | `<h1>Reached vpc-b over VPC peering</h1>` | | ✅ |
| 2 | Reach `vpc-c` through the Transit Gateway | `curl -m 5 http://10.2.1.10:443` | `<h1>Reached vpc-c through the Transit Gateway</h1>` | | ✅ |
| 3 | Peering connection is active | VPC > Peering connections > `secure-vpc-to-vpc-b` | Status **Active** | | ✅ |
| 4 | Transit Gateway attachments are available | VPC > Transit gateway attachments | `tgw-attach-secure-vpc` and `tgw-attach-vpc-c` both **Available** | | ✅ |
| 5 | Transit Gateway learned both VPCs | VPC > Transit gateway route tables > Routes | `10.0.0.0/16` and `10.2.0.0/16`, both **Propagated** | | ✅ |
| 6 | New routes exist on `app-rt` only | VPC > Route tables > `app-rt`, then `public-rt` and `db-rt` | `app-rt` has `10.1.0.0/16`, `10.2.0.0/16` and the S3 prefix list. `public-rt` and `db-rt` are unchanged. | | ✅ |
| 7 | S3 is reached through the gateway endpoint | `curl -sI https://s3.eu-central-1.amazonaws.com` | A response header with `Server: AmazonS3` | | ✅ |
| 8 | SSM resolves to a private address | `getent hosts ssm.eu-central-1.amazonaws.com` | An address inside `10.0.11.0/24` | | ✅ |
| 9 | Session Manager works through the endpoints | Open a new Session Manager session on `app-server-a` | Session opens | | ✅ |
| 10 | Other ports to `vpc-b` are blocked | `curl -m 5 http://10.1.1.10:80` | Timeout after 5 seconds | | ✅ |
| 11 | `vpc-b` and `vpc-c` are isolated from each other | VPC > Route tables > `vpc-b-rt` and `vpc-c-rt` | Each has only its local route and `10.0.0.0/16` | | ✅ |
| 12 | Week 1 still works | Repeat Week 1 tests 1 (ALB page) and 3 (`curl https://ifconfig.me`) | Same results as in Week 1 | | ✅ |
| 13 | Site-to-Site VPN (only if `EnableVpn=true`) | VPC > Site-to-Site VPN connections > `secure-s2s-vpn` | State **Available**, configuration file can be downloaded | | ✅ |

## 2. Evidence

Add screenshots here (blur or crop the AWS Account ID before uploading):

- Deployment: `../screenshots/01-stack-create-complete.png`
- Tests 1 and 2: `../screenshots/02-curl-peering-and-tgw.png`
- Test 3: `../screenshots/03-peering-active.png`
- Tests 4 and 5: `../screenshots/04-tgw-attachments.png` and `../screenshots/05-tgw-route-table.png`
- Test 6: `../screenshots/06-app-rt-routes.png`
- Tests 7 and 8: `../screenshots/07-endpoints-list.png` and `../screenshots/08-s3-and-ssm-dns.png`
- Test 10: `../screenshots/09-port-80-timeout.png`
- Test 11: `../screenshots/10-vpc-b-and-vpc-c-routes.png`

## 3. Interpretation

- **Tests 1 and 3** show the peering path works end to end: route in `app-rt`, peering connection, route back in `vpc-b-rt`, and the test Security Group.
- **Tests 2, 4 and 5** show the hub-and-spoke path works: the Transit Gateway learned both VPC ranges by propagation and forwards traffic between its attachments.
- **Test 6** shows segmentation at the routing layer. Only the application tier can use the new connections.
- **Tests 7, 8 and 9** show AWS service traffic stays private. S3 is reached through the gateway endpoint, and the Systems Manager name resolves to a private IP in `app-a`, so Session Manager no longer depends on the NAT Gateway.
- **Test 10** is a deliberate negative test. The same server answers on 443 but not on 80, because `app-sg` allows outbound 443 only and the test Security Group allows inbound 443 only.
- **Test 11** shows peering is not transitive and that `vpc-b` is not part of the hub: there is no route between `vpc-b` and `vpc-c` in either direction.
- **Test 12** confirms the Week 2 changes did not break any Week 1 path.
