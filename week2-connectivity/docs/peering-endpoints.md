# Week 2: Peering, Endpoints & Transit Gateway Setup

All resources below are created by `week2-connectivity.yaml`. Security follows the same two ideas as Week 1: least privilege, and no default "allow all outbound".

## 1. VPC Peering

| Setting | Value |
|---------|-------|
| Name | `secure-vpc-to-vpc-b` |
| Requester | `secure-vpc` (`10.0.0.0/16`) |
| Accepter | `vpc-b-peering` (`10.1.0.0/16`) |
| Account / region | Same account, same region (accepted automatically) |
| Routes | `app-rt`: `10.1.0.0/16` to the peering. `vpc-b-rt`: `10.0.0.0/16` to the peering. |

A peering connection does nothing until **both** sides have a route. The route is added to `app-rt` only, so the public and data subnets of `secure-vpc` cannot use the peering even though it exists at the VPC level.

Peering is **not transitive**: `vpc-b` can talk to `secure-vpc`, but it cannot use `secure-vpc` to reach `vpc-c`, the internet, or the VPN.

## 2. Transit Gateway

| Setting | Value |
|---------|-------|
| Name | `secure-tgw` |
| Default route table association | Enabled |
| Default route table propagation | Enabled |
| DNS support | Enabled |

| Attachment | VPC | Subnet |
|------------|-----|--------|
| `tgw-attach-secure-vpc` | `secure-vpc` | `app-a` (`10.0.11.0/24`) |
| `tgw-attach-vpc-c` | `vpc-c-tgw-spoke` | `vpc-c-private-a` (`10.2.1.0/24`) |

With propagation enabled, the Transit Gateway route table learns `10.0.0.0/16` and `10.2.0.0/16` from the two attachments. Each VPC still needs its own route **towards** the Transit Gateway: `app-rt` has `10.2.0.0/16`, and `vpc-c-rt` has `10.0.0.0/16`.

## 3. Gateway Endpoint (S3)

| Setting | Value |
|---------|-------|
| Name | `secure-s3-gateway-endpoint` |
| Type | Gateway |
| Service | `com.amazonaws.eu-central-1.s3` |
| Route table | `app-rt` |
| Hourly charge | None |

A gateway endpoint adds a route to `app-rt` whose destination is the S3 **prefix list** (`pl-...`) and whose target is the endpoint. Traffic from the application subnets to S3 then stays on the AWS network instead of going through the NAT Gateway. The existing `app-sg` rule (outbound 443 to `0.0.0.0/0`) already covers it.

## 4. Interface Endpoints (AWS PrivateLink)

Interface endpoints are the consumer side of **AWS PrivateLink**: each one places a network interface with a private IP in the subnet, and the service is reached through that interface.

| Endpoint | Service | Subnet | Private DNS |
|----------|---------|--------|-------------|
| `secure-ssm-endpoint` | `com.amazonaws.eu-central-1.ssm` | `app-a` | Enabled |
| `secure-ssmmessages-endpoint` | `com.amazonaws.eu-central-1.ssmmessages` | `app-a` | Enabled |
| `secure-ec2messages-endpoint` | `com.amazonaws.eu-central-1.ec2messages` | `app-a` | Enabled |

With private DNS enabled, the normal service name (for example `ssm.eu-central-1.amazonaws.com`) resolves to the endpoint's private IP inside the VPC. The SSM Agent on `app-server-a` needs no configuration change: Session Manager traffic simply stops leaving through the NAT Gateway.

### PrivateLink for our own services (design)

The same mechanism can publish a private service to another VPC without peering:

1. The provider VPC places the service behind a **Network Load Balancer**.
2. The provider creates a **VPC endpoint service** that points to the NLB and approves which accounts may connect.
3. The consumer VPC creates an **interface endpoint** for that service.

Unlike peering, PrivateLink exposes **one service on one port**, in one direction, and works even when the two VPCs have overlapping CIDR ranges. This part is documented as a design and was not deployed, because the NLB adds an hourly charge.

## 5. Security Groups Added in Week 2

### `secure-endpoint-sg` (interface endpoints)

| Direction | Protocol / Port | Source or destination | Purpose |
|-----------|-----------------|-----------------------|---------|
| Inbound | TCP 443 | `10.0.0.0/16` | HTTPS from `secure-vpc` to the endpoints |
| Outbound | none | none | Endpoints initiate no connections |

### `vpc-b-test-sg` and `vpc-c-test-sg` (test servers)

| Direction | Protocol / Port | Source or destination | Purpose |
|-----------|-----------------|-----------------------|---------|
| Inbound | TCP 443 | `10.0.11.0/24` (`app-a`) | Test port from the application tier |
| Inbound | TCP 443 | `10.0.12.0/24` (`app-b`) | Test port from the application tier |
| Outbound | none | none | Replies are sent automatically because Security Groups are stateful |

The test servers accept traffic from the **application subnets only**, not from the whole `10.0.0.0/16`. Even if a route existed from the public or data tier, the Security Group would still refuse it.

### Week 1 groups

**No Week 1 Security Group or NACL was changed.** The tests use TCP 443 because `app-sg` already allows it outbound and `app-nacl` already allows it outbound with ephemeral-port replies inbound.

## 6. Defense in Depth: Request Path

```
app-server-a --443--> [app-nacl out 100] --> app-rt --> peering  --> vpc-b-test-sg --> vpc-b-test-server
app-server-a --443--> app-rt --> TGW attachment --> secure-tgw --> vpc-c-test-sg --> vpc-c-test-server
app-server-a --443--> secure-endpoint-sg --> SSM interface endpoint (same subnet)
app-server-a --443--> app-rt (prefix list) --> S3 gateway endpoint
```

## 7. Findings

- Private connectivity to two other VPCs was added without opening any new port in Week 1 and without giving any new VPC internet access.
- Segmentation is enforced in three places: the route tables (only `app-rt` has the routes), the test Security Groups (only the application subnets are allowed), and the non-transitive nature of peering.
- Systems Manager and S3 traffic from the application tier no longer depends on the NAT Gateway.
