# Lab 01 — Multi-VPC Networking with Transit Gateway

**Domain:** 1.1 Architect network connectivity strategies  
**Time:** 60–90 min | **Est. cost if destroyed same day:** < $1 (no NAT)

## Theory (5 min)

For >2–3 VPCs, mesh peering becomes unmanageable and **is not transitive**. Transit Gateway provides a hub-and-spoke with:

- Attachments (VPC, VPN, DX Gateway, Peering)
- Route tables for **segmentation** (prod cannot talk to sandbox)
- Optional Appliance Mode for inspection VPCs

## What you build

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────┐
│  Spoke Prod │────▶│  Transit Gateway │◀────│ Spoke Shared│
│ 10.1.0.0/16 │     │   (hub)          │     │ 10.0.0.0/16 │
└─────────────┘     └────────┬─────────┘     └─────────────┘
                             │
                    ┌────────▼─────────┐
                    │  Spoke NonProd   │
                    │  10.2.0.0/16     │
                    └──────────────────┘
```

- 3 VPCs, public subnets only (cost-safe; no NAT)
- TGW with **two route tables**: `prod-shared` and `nonprod-shared`
- NonProd isolated from Prod (exam classic)
- Optional ICMP test instances (t4g.nano) — disable with `enable_test_instances = false`

## Objectives

1. Deploy hub-spoke with TGW
2. Segment traffic via TGW route tables
3. Explain when you'd pick peering / PrivateLink / Lattice instead
4. Tear down completely

## Deploy

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# set allowed_cidr to YOUR_IP/32
terraform init && terraform apply
```

## Validate

```bash
# From outputs: SSM into prod instance (if enabled) and ping shared
aws ssm start-session --target <prod_instance_id>
# ping <shared_private_ip>
```

Prod ↔ Shared: works. NonProd ↔ Prod: should **fail**. NonProd ↔ Shared: works.

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
# or: terraform destroy -auto-approve
```

## Exam angles

- Overlapping CIDRs → peering fails; plan IPAM early
- Transitive routing needed → TGW not peering
- Isolate environments → separate TGW route tables (or separate TGWs)
- Shared services VPC → attach to all route tables
