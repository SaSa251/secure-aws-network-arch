# Week 2: VPN Configuration & Hybrid Connectivity

This document covers the three ways an external network reaches `secure-vpc`: Site-to-Site VPN, Client VPN and Direct Connect.

| Option | Status in this project |
|--------|------------------------|
| Site-to-Site VPN | Included in `week2-connectivity.yaml`, off by default (`EnableVpn=false`) |
| Client VPN | Design only |
| Direct Connect | Concept comparison only (needs a physical circuit) |

## 1. Site-to-Site VPN

### Design

The VPN terminates on the **Transit Gateway**, not on a single VPC. Every spoke attached to `secure-tgw` can then reach the on-premises network through the same connection.

```
On-premises router  ==== IPsec tunnel 1 ====  secure-tgw  ---- secure-vpc
 (customer gateway) ==== IPsec tunnel 2 ====              ---- vpc-c
```

| Resource | Name | Setting |
|----------|------|---------|
| Customer gateway | `onprem-cgw` | Public IPv4 of the on-premises router, BGP ASN 65000 |
| VPN connection | `secure-s2s-vpn` | Type `ipsec.1`, attached to `secure-tgw`, static routing |
| Tunnels | 2 | AWS creates two tunnels in different Availability Zones for redundancy |

### How to enable it

1. Update the stack `week2-connectivity` with `EnableVpn=true` and `OnPremPublicIp=<public IPv4 of the router>`.
2. In the VPC console open **Site-to-Site VPN connections**, select `secure-s2s-vpn`, and choose **Download configuration** for the vendor of the router. The file contains the two tunnel outside IPs, the pre-shared keys, and the IKE and IPsec parameters.
3. Apply the configuration on the on-premises device.
4. Add a **static route** for the on-premises CIDR in the Transit Gateway route table, pointing to the VPN attachment.
5. Add a route for the on-premises CIDR in `app-rt`, pointing to `secure-tgw`.

The downloaded configuration contains **pre-shared keys**. It must not be committed to the repository.

### Tunnel parameters (AWS defaults)

| Parameter | Value |
|-----------|-------|
| IKE version | IKEv1 or IKEv2 |
| Authentication | Pre-shared key (one per tunnel) |
| Encryption | AES-128 or AES-256 |
| Integrity | SHA-1 or SHA-2 |
| Diffie-Hellman groups | Phase 1 and phase 2 groups negotiated with the device |
| Dead peer detection | Enabled |
| Inside tunnel addresses | `/30` from `169.254.0.0/16`, one per tunnel |

### Expected state

| State | Meaning |
|-------|---------|
| Connection **Available**, tunnels **Down** | AWS side is ready. Nothing is configured on the other side yet. This is the expected state when the customer gateway IP is not a real VPN device. |
| Tunnels **Up** | The on-premises device has established IPsec. Traffic flows once the routes in steps 4 and 5 exist. |

### Security controls

- Traffic is encrypted end to end between the customer gateway and the Transit Gateway.
- The on-premises network is reachable from the **application tier only**, because only `app-rt` gets the route.
- On-premises sources still have to pass `app-nacl` and `app-sg`, which today allow inbound traffic only from the load balancer. A rule for on-premises clients would be added deliberately, per port.

## 2. Client VPN (design)

Client VPN gives **individual users** (administrators, remote staff) an encrypted connection into the VPC from their laptop, using an OpenVPN-based client.

| Setting | Planned value |
|---------|---------------|
| Authentication | Mutual TLS: a server certificate and a client certificate in AWS Certificate Manager |
| Client CIDR | `10.100.0.0/22` (must not overlap any VPC) |
| Associated subnet | `app-a` |
| Authorization rule | Allow `10.0.11.0/24` and `10.0.12.0/24` only |
| Split tunnel | Enabled, so only VPC traffic uses the VPN |
| Connection logging | CloudWatch Logs |

Setup steps:

1. Generate a certificate authority, a server certificate and a client certificate (for example with easy-rsa) and import them into ACM.
2. Create the Client VPN endpoint with the settings above.
3. Associate the endpoint with `app-a`.
4. Add the authorization rule and confirm the route to `10.0.0.0/16`.
5. Download the client configuration file, add the client certificate and key, and connect.

Client VPN was not deployed: it is billed per endpoint association and per connected client per hour, and the project already has administrative access through Session Manager with no inbound port.

## 3. Direct Connect (concept)

Direct Connect is a **dedicated physical link** between a data center and AWS. It cannot be created in a lab because it needs a cross-connect at a Direct Connect location.

| Topic | Site-to-Site VPN | Direct Connect |
|-------|------------------|----------------|
| Path | Public internet, encrypted with IPsec | Private circuit, not over the internet |
| Setup time | Minutes | Weeks (physical provisioning) |
| Bandwidth | Up to about 1.25 Gbps per tunnel | 50 Mbps to 100 Gbps |
| Latency | Variable | Consistent |
| Encryption | Built in | Not encrypted by default (add MACsec or run a VPN over it) |
| Cost | Low, hourly | Port-hours plus the circuit |
| Typical use | Quick start, backup link, small sites | Large, steady, latency-sensitive traffic |

A common production design is **Direct Connect as the primary link with a Site-to-Site VPN as backup**, both attached to the same Transit Gateway. The hub built in this project supports that layout without changing the spokes.

## 4. Summary

| Need | Choice |
|------|--------|
| Connect a whole office or data center | Site-to-Site VPN on the Transit Gateway |
| Connect individual remote users | Client VPN |
| High-volume, predictable hybrid traffic | Direct Connect, with a VPN as backup |
| Administer servers in this project | Session Manager (no VPN needed) |
