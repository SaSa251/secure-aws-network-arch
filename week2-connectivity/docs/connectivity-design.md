# Week 2: Connectivity Design & CIDR Plan

**Region:** eu-central-1 (Frankfurt)
**Base network:** `secure-vpc`, `10.0.0.0/16` (built in Week 1)

## 1. Design Goals

- Connect `secure-vpc` to other networks **without exposing anything to the internet**. Every new path is private.
- Show two ways to connect VPCs and compare them: **VPC peering** (point to point) and **Transit Gateway** (hub-and-spoke).
- Keep AWS service traffic inside the AWS network with **VPC endpoints** (a gateway endpoint for S3, interface endpoints for Systems Manager).
- Prepare the hub for **hybrid connectivity**: a Site-to-Site VPN attaches to the same Transit Gateway.
- Keep the Week 1 segmentation: only the application tier gets the new routes. The public and data tiers stay isolated from the new networks.

## 2. Address Plan

No CIDR ranges overlap, which is a requirement for both peering and Transit Gateway routing.

| VPC | CIDR | Role | Connected to `secure-vpc` by |
|-----|------|------|------------------------------|
| `secure-vpc` | `10.0.0.0/16` | Week 1 three-tier network | n/a |
| `vpc-b-peering` | `10.1.0.0/16` | Peered VPC (for example a shared-services or partner VPC) | VPC peering `secure-vpc-to-vpc-b` |
| `vpc-c-tgw-spoke` | `10.2.0.0/16` | Spoke VPC on the hub | Transit Gateway `secure-tgw` |
| On-premises (optional) | Any range that does not overlap the three VPCs | Simulated data center | Site-to-Site VPN on `secure-tgw` |

### Subnets added in Week 2

| Subnet | VPC | AZ | CIDR | Internet access | Route table |
|--------|-----|----|------|-----------------|-------------|
| `vpc-b-private-a` | `vpc-b-peering` | eu-central-1a | `10.1.1.0/24` | None | `vpc-b-rt` |
| `vpc-c-private-a` | `vpc-c-tgw-spoke` | eu-central-1a | `10.2.1.0/24` | None | `vpc-c-rt` |

Neither new VPC has an Internet Gateway or a NAT Gateway. They can be reached only from `secure-vpc`.

## 3. Hub-and-Spoke Model

```
                      +-----------------------+
                      |  Transit Gateway      |
                      |  secure-tgw  (hub)    |
                      +-----------------------+
                        |          |         :
            attachment  |          |         :  VPN attachment (optional)
                        |          |         :
              +-----------+   +-----------+   +---------------+
              | secure-vpc|   |  vpc-c    |   | On-premises   |
              | 10.0.0.0  |   | 10.2.0.0  |   | customer gw   |
              |   /16     |   |   /16     |   |               |
              +-----------+   +-----------+   +---------------+
                    |
        VPC peering | (point to point, not through the hub)
                    |
              +-----------+
              |  vpc-b    |
              | 10.1.0.0  |
              |   /16     |
              +-----------+
```

The Transit Gateway uses its **default route table** with automatic association and propagation: every attachment learns the CIDR of every other attachment. A new VPC or a VPN becomes reachable by adding one attachment, with no change to the existing spokes.

## 4. Peering vs Transit Gateway

| Topic | VPC peering | Transit Gateway |
|-------|-------------|-----------------|
| Topology | One connection per pair of VPCs | One hub, each VPC attaches once |
| Transitive routing | **No.** `vpc-b` cannot reach `vpc-c` through `secure-vpc`. | Yes, between all attachments in the same TGW route table |
| Connections needed for n VPCs | n(n-1)/2 (full mesh) | n attachments |
| VPN / Direct Connect | Not supported on a peering | Attach once, shared by all spokes |
| Hourly charge | None | Per attachment |
| Data charge | Standard data transfer only | Per GB processed |
| Best for | A few VPCs with simple needs | Many VPCs, hybrid connectivity, central control |

Both are built in this lab so the two behaviours can be compared from the same test client.

## 5. Design Decisions & Trade-offs

| Decision | Reason | Trade-off |
|----------|--------|-----------|
| New routes added to `app-rt` only | Least privilege at the routing layer: the public and data tiers have no reason to reach the other VPCs | A resource in another tier that later needs access requires an explicit route change. |
| Test servers listen on TCP 443 | The Week 1 `app-sg` allows outbound 443 and 3306 only. Using 443 means **no Week 1 rule had to be loosened** for the tests. | The test listener serves plain HTTP on port 443, which is unusual. It is a lab listener, not a real service. |
| Test servers have no internet access and no packages installed | The new VPCs stay fully private. The listener is `python3 -m http.server`, which ships with Amazon Linux 2023. | The test servers cannot be patched or reached with Session Manager. They are disposable. |
| Fixed private IPs (`10.1.1.10`, `10.2.1.10`) | Test commands and documentation stay the same on every deployment | Fixed addresses are not a production practice. |
| Interface endpoints placed in `app-a` only | Same subnet as `app-server-a`, so the Week 1 `app-nacl` is not in the path and did not need new rules. Also halves the hourly cost. | No endpoint in the second AZ. Production would place one per AZ and add NACL rules for 443 between the app subnets. |
| Transit Gateway attachment in `app-a` only | The only client is in `app-a`, and attachment subnets should match the AZs in use | A workload in `app-b` would need the attachment extended to that AZ. |
| Site-to-Site VPN optional and off by default | It is billed per hour and needs a real public IP for the customer gateway | The tunnel stays DOWN unless a real device is configured on the other side. |
