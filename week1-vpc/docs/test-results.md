# Week 1: Connectivity Test Results

**Date:** 2026-12-03 | **Region:** eu-central-1 | **Tester:** Mustafa

Tests were run from the EC2 instance through AWS Systems Manager Session Manager, and from a web browser. Status: ✅ passed, ⬜ still to run. The final run used the CloudFormation template `iac/week1-vpc.yaml` (stack `secure-network-test`), which built the whole environment, including the NACLs, from scratch.

## 1. Results

| # | Test | Command / action | Expected | Result | Status |
|---|------|------------------|----------|--------|--------|
| 1 | Web page through the load balancer | Open `http://<ALB-DNS-name>` in a browser | Page "Secure AWS Network - app-server-a" | Page displayed over the ALB DNS name | ✅ |
| 2 | Local web server | `curl localhost` (from the EC2 instance) | Same page | `<h1>Secure AWS Network - app-server-a</h1>` | ✅ |
| 3 | Outbound internet through the NAT Gateway | `curl https://ifconfig.me` | Returns the Elastic IP of `secure-nat` | `3.66.109.223`, identical to the stack output `NatElasticIp` | ✅ |
| 4 | Outbound HTTP (port 80) is blocked | `curl ifconfig.me` | Request hangs (timeout), because `app-sg` allows only 443 and 3306 outbound | The command hung and had to be interrupted | ✅ |
| 5 | Database connectivity from the app tier | `mysql -h <RDS-endpoint> -u admin -p`, then `SHOW DATABASES;` | Connection succeeds, `appdb` is listed | Connected; `appdb` listed (5 rows) | ✅ |
| 6 | Load balancer health check | Target groups > `app-tg` > Targets | Status **Healthy** | 1 target, 1 Healthy, 0 Unhealthy | ✅ |
| 7 | EC2 has no public address | Instance details | Public IPv4 address is empty | | ✅ |
| 8 | Database is not public | RDS > `secure-db` > Connectivity | Publicly accessible: **No** | Publicly accessible: No | ✅ |
| 9 | Re-test after NACLs were applied | Repeat tests 1, 3, 5 and 6 | Same results as before the NACLs | Tests 1, 3, 5, 6 passed with the NACLs already applied by the template | ✅ |

## 2. Evidence

Add screenshots here (blur or crop the AWS Account ID before uploading):

- Test 1: `../screenshots/01-alb-page.png`
- Test 3: `../screenshots/03-curl-ifconfig.png` and `../screenshots/02-nat-elastic-ip.png`
- Test 5: `../screenshots/04-mysql-show-databases.png`
- Test 6: `../screenshots/05-target-group-healthy.png`
- Test 8: `../screenshots/06-rds-not-public.png`
- Deployment: `../screenshots/07-stack-create-complete.png`

## 3. Interpretation

- **Tests 1 and 6** show the full public path works: Internet, Internet Gateway, ALB, `app-sg`, EC2.
- **Test 3** shows a private server with no public IP reaches the internet only through the NAT Gateway, and that the returned address is the NAT's Elastic IP, not the instance's.
- **Test 4** is a deliberate negative test. The same request over port 80 fails, proving outbound traffic is restricted to what is needed.
- **Test 5** shows the application tier can reach the database on port 3306, while **test 8** and the route table (`db-rt` has no internet route) show the database cannot be reached from outside.
- **Test 9** confirms the Network ACLs, including the ephemeral-port rules for reply traffic, do not break any allowed path.
