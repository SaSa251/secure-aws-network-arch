# Week 2: Deployment Notes (Peering, Transit Gateway, Endpoints, VPN)

**Region:** eu-central-1 (Frankfurt) | **Base VPC:** `secure-vpc` (`10.0.0.0/16`) | **Stack:** `week2-connectivity`

## 1. Prerequisite

The Week 1 stack (`secure-network-test`) must exist and be in `CREATE_COMPLETE`. Week 2 adds resources to its VPC and routes to its `app-rt` route table. It does not modify the Week 1 stack itself.

## 2. Stack Parameters

| Parameter | Value used | Where to find it |
|-----------|------------|------------------|
| `Week1VpcId` | `secure-vpc` | Drop-down in the console |
| `AppSubnetAId` | `app-a` (`10.0.11.0/24`) | Drop-down in the console |
| `AppRouteTableId` | ID of `app-rt` (`rtb-...`) | VPC console > Route tables |
| `EnableTransitGateway` | `true` | |
| `EnableSsmEndpoints` | `true` | |
| `EnableVpn` | `false` | Set to `true` only with a real `OnPremPublicIp` |
| `OnPremPublicIp` | empty | Public IPv4 of the on-premises router |
| `LatestAmiId` | default | Latest Amazon Linux 2023 |

Resource IDs change every time the Week 1 stack is rebuilt, so they are looked up at deploy time and not stored in the template.

## 3. Build Order

CloudFormation resolves the order from the dependencies in the template:

1. `vpc-b-peering` and `vpc-c-tgw-spoke`, each with one private subnet and a route table
2. VPC peering connection between `secure-vpc` and `vpc-b-peering`
3. Peering routes on `app-rt` and `vpc-b-rt`
4. Transit Gateway `secure-tgw`
5. Two Transit Gateway attachments (`secure-vpc` and `vpc-c-tgw-spoke`)
6. Transit Gateway routes on `app-rt` and `vpc-c-rt`, created only after the attachments exist
7. S3 gateway endpoint on `app-rt`
8. Endpoint Security Group, then the three Systems Manager interface endpoints in `app-a`
9. Test Security Groups and the two test servers
10. Optional: customer gateway and Site-to-Site VPN on the Transit Gateway

The Transit Gateway and its attachments are the slowest part of the deployment.

## 4. Test Servers

| Setting | `vpc-b-test-server` | `vpc-c-test-server` |
|---------|---------------------|---------------------|
| AMI | Amazon Linux 2023 | Amazon Linux 2023 |
| Instance type | `t3.micro` | `t3.micro` |
| Subnet | `vpc-b-private-a` | `vpc-c-private-a` |
| Private IP | `10.1.1.10` | `10.2.1.10` |
| Public IP | None | None |
| Security group | `vpc-b-test-sg` | `vpc-c-test-sg` |
| Key pair / IAM role | None | None |

User data (starts a small listener, no packages needed):

```bash
#!/bin/bash
mkdir -p /opt/web
echo "<h1>Reached vpc-b over VPC peering</h1>" > /opt/web/index.html
systemd-run --unit=testweb --working-directory=/opt/web /usr/bin/python3 -m http.server 443
```

The listener uses TCP 443 because that is the only general outbound port the Week 1 `app-sg` allows. It serves plain HTTP, so the test command is `curl http://10.1.1.10:443`.

## 5. Issues Encountered

| Issue | Cause | Fix |
|-------|-------|-----|
| | | |

Record any deployment or test problem here, in the same format as Week 1. Things to watch for:

- **A test `curl` times out right after the stack completes.** The test server may still be booting. Wait a minute and repeat.
- **Session Manager stops connecting after the deployment.** The interface endpoints are the first thing to check: the endpoint Security Group must allow 443 from `10.0.0.0/16`. As a fallback, update the stack with `EnableSsmEndpoints=false` and Session Manager returns to the NAT path.
- **The stack rolls back.** Open the **Events** tab and read the first `CREATE_FAILED` row. The rows after it are only the rollback.

## 6. Cost Notes

Billed per hour while the stack exists: the two Transit Gateway attachments, the three interface endpoints, the two test instances, and the VPN connection if enabled. The VPC peering connection and the S3 gateway endpoint have no hourly charge.

Delete order:

1. Delete the stack `week2-connectivity` first.
2. Wait for `DELETE_COMPLETE`.
3. Only then delete the Week 1 stack `secure-network-test`.

Week 1 cannot be deleted while Week 2 exists, because Week 2 has routes, endpoints and an attachment inside the Week 1 VPC.
