# Lab 02 — Hybrid Connectivity Patterns (VPN + DNS + PrivateLink)

**Domain:** 1.1 Hybrid networking & DNS  
**Time:** 75–90 min | **Est. cost:** < $2 if destroyed same day (VPN connection hourly)

## Theory

Hybrid exam favorites:

| Pattern | Role |
|---------|------|
| Site-to-Site VPN | Encrypted tunnel; often backup to Direct Connect |
| Direct Connect | Dedicated private connectivity; still encrypt for compliance |
| DX + VPN failover | High availability hybrid |
| Route 53 Resolver | Bidirectional DNS between VPC and on-prem |
| PrivateLink | Private service consumption without VPC peering |

You rarely have real on-prem in a study account. This lab **simulates** on-prem with a second VPC + Software VPN customer gateway pattern concepts, and implements **Resolver endpoints** + a **PrivateLink** producer/consumer pair.

## What you build

1. “On-prem” VPC + “Cloud” VPC  
2. Route 53 Resolver **outbound** endpoint + forwarding rule stub (to illustrate)  
3. PrivateLink: NLB + endpoint service in provider VPC; interface endpoint in consumer VPC  
4. Theory notes for DX Gateway + TGW attachment (no real DX — expensive/slow to provision)

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Destroy

```bash
terraform destroy -auto-approve
```

## Exam angles

- “Resolve on-prem names from VPC” → Resolver outbound + forwarding rule  
- “On-prem resolves Route 53 private zones” → Resolver inbound + on-prem conditional forwarder  
- “Customers consume your SaaS privately” → PrivateLink endpoint service  
- “DX single point of failure” → redundant DX + VPN backup
