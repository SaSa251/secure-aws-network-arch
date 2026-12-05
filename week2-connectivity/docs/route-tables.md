# Week 2: Route Table Documentation

Routes marked **new** were added in Week 2. Everything else is unchanged from Week 1.

## 1. `secure-vpc` (`10.0.0.0/16`)

| Route table | Destination | Target | Added in | Associated subnets |
|-------------|-------------|--------|----------|--------------------|
| `public-rt` | `10.0.0.0/16` | local | Week 1 | `public-a`, `public-b` |
| | `0.0.0.0/0` | `secure-igw` | Week 1 | |
| `app-rt` | `10.0.0.0/16` | local | Week 1 | `app-a`, `app-b` |
| | `0.0.0.0/0` | `secure-nat` | Week 1 | |
| | `10.1.0.0/16` | VPC peering `secure-vpc-to-vpc-b` | **new** | |
| | `10.2.0.0/16` | Transit Gateway `secure-tgw` | **new** | |
| | S3 prefix list (`pl-...`) | `secure-s3-gateway-endpoint` | **new** | |
| `db-rt` | `10.0.0.0/16` | local only | Week 1 | `db-a`, `db-b` |

`public-rt` and `db-rt` were not touched. The load balancer subnets and the database subnets have no path to `vpc-b` or `vpc-c`.

## 2. `vpc-b-peering` (`10.1.0.0/16`)

| Route table | Destination | Target | Associated subnets |
|-------------|-------------|--------|--------------------|
| `vpc-b-rt` | `10.1.0.0/16` | local | `vpc-b-private-a` |
| | `10.0.0.0/16` | VPC peering `secure-vpc-to-vpc-b` | |

No default route: `vpc-b` has no internet access, and no route to `10.2.0.0/16`.

## 3. `vpc-c-tgw-spoke` (`10.2.0.0/16`)

| Route table | Destination | Target | Associated subnets |
|-------------|-------------|--------|--------------------|
| `vpc-c-rt` | `10.2.0.0/16` | local | `vpc-c-private-a` |
| | `10.0.0.0/16` | Transit Gateway `secure-tgw` | |

No default route: `vpc-c` has no internet access, and no route to `10.1.0.0/16`.

## 4. Transit Gateway Route Table (default)

| Destination | Attachment | Route type |
|-------------|------------|------------|
| `10.0.0.0/16` | `tgw-attach-secure-vpc` | Propagated |
| `10.2.0.0/16` | `tgw-attach-vpc-c` | Propagated |
| On-premises CIDR (optional) | VPN attachment | Static (added by hand when the VPN is enabled) |

## 5. Reachability Matrix

Rows are the source, columns are the destination. "Yes" means a route exists in both directions.

| From \ To | `secure-vpc` app tier | `secure-vpc` public tier | `secure-vpc` data tier | `vpc-b` | `vpc-c` | Internet |
|-----------|-----------------------|--------------------------|------------------------|---------|---------|----------|
| **app tier** | n/a | Yes (local) | Yes (local) | **Yes** (peering) | **Yes** (TGW) | Outbound only (NAT) |
| **public tier** | Yes (local) | n/a | Yes (local) | No route | No route | Yes (IGW) |
| **data tier** | Yes (local) | Yes (local) | n/a | No route | No route | No route |
| **`vpc-b`** | Yes (peering) | No return route | No return route | n/a | No route | No route |
| **`vpc-c`** | Yes (TGW) | No return route | No return route | No route | n/a | No route |

"Local" routes inside `secure-vpc` are still filtered by the Week 1 Security Groups and NACLs. A route is necessary for traffic to flow, but it is not sufficient.

"No return route" means the other VPC has a route to all of `10.0.0.0/16`, but the public and data subnets have no route back, so a connection cannot complete.

## 6. Why the Routes Are Scoped This Way

- **Routes are the first layer of segmentation.** A subnet with no route to a network cannot reach it, whatever the Security Groups say.
- **`vpc-b` and `vpc-c` are isolated from each other.** Peering is not transitive, and `vpc-b` is not attached to the Transit Gateway.
- **The data tier never leaves `secure-vpc`.** `db-rt` still contains only the local route, exactly as in Week 1.
