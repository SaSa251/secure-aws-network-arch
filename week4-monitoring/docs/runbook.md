# Incident Response Runbook — Simulated Compromised EC2

**Scenario:** training simulation only. No actual compromise is asserted.

## 1. Detect and triage
1. Review CloudWatch Flow Logs for unusual ACCEPT/REJECT patterns, repeated attempts, unexpected destinations, and unusual ports.
2. Record observation time and timezone, source/destination IPs, ports, protocol, action, ENI, and relevant log events.
3. Map the suspicious private IP and ENI to the EC2 instance in the correct Region and VPC.
4. Record severity, analyst, incident lead, and escalation rationale.

## 2. Example simulated resource
- Region: `eu-central-1`
- Instance: `i-0a739c8b21685a527`
- Private IP: `10.0.11.187`
- ENI: `eni-097780aac59d3d8fb`

## 3. Preserve evidence
1. Capture instance details, private IP, ENI, security groups, subnet, and attached EBS volume IDs.
2. Preserve relevant Flow Logs and note the time range/timezone.
3. Create an EBS snapshot only with resource-owner authorization; record snapshot ID, volume ID, timestamp, and tags.
4. Preserve screenshots and document every change.
5. Do not terminate or reboot before evidence requirements and authorization are considered.

## 4. Contain and isolate
1. Obtain incident lead/resource-owner approval before modifying shared or production resources.
2. Prepare a dedicated restrictive isolation security group in the correct VPC.
3. Assess whether removing all inbound/outbound access would block management or forensic access; retain only explicitly approved access if required.
4. Attach the isolation group to the affected ENI only after authorization and identity verification.
5. Verify the action and record time, previous/new rules, operator, and approval.

**Warning:** A security group with no inbound or outbound rules can block management and forensic connectivity. Do not apply blindly. Do not claim an instance was isolated unless attachment and resulting behavior were verified.

## 5. Investigate, eradicate, and recover
1. Investigate host logs, processes, persistence, credentials, and network connections using an authorized forensic method.
2. Determine entry vector and scope; rotate/revoke exposed credentials and secrets as appropriate.
3. Rebuild from a trusted image or restore a known-clean backup.
4. Patch the system and restore only validated data/configuration.
5. Apply least-privilege security groups and validate application/management connectivity.
6. Monitor Flow Logs and host telemetry; close only after validation and documentation.
