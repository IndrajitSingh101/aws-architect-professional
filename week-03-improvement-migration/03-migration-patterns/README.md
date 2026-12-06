# Lab 03 — Migration Patterns (7 Rs + Migration Hub)

**Domain:** 4.1 Assess and plan migrations  
**Time:** 90 min (workshop) | **Est. cost:** &lt; $0.10

## Theory — The 7 Rs

| Strategy | Meaning | Example AWS path |
|----------|---------|------------------|
| **Retire** | Turn off | Decommission VM, save cost |
| **Retain** | Keep as-is (for now) | Mainframe not ready |
| **Rehost** | Lift-and-shift | **MGN** → EC2 |
| **Relocate** | Hypervisor-level move | **VMware Cloud on AWS** |
| **Repurchase** | Move to SaaS | Salesforce, Workday |
| **Replatform** | Lift with tweaks | Oracle on RDS, containers on ECS |
| **Refactor / Re-architect** | Redesign | Monolith → microservices, serverless |

Also know: **Retain** vs **Rehost** trade-offs, **DMS** vs **MGN** vs **Snow** family.

## Architecture (minimal IaC)

- **SSM parameter** records intended **Migration Hub home region** (set once per account in console: Migration Hub → Get started)
- **S3 bucket + IAM role** ready for **AWS DataSync** or bulk upload staging
- No agents deployed (cost-safe)

## 7 Rs workshop (do on paper)

For each workload, pick a primary R and note risk:

1. **Internal PHP monolith**, 200 GB, low change velocity → ?  
2. **SAP ECC** on VMware, 30 TB, licensed per socket → ?  
3. **Marketing static site** 2 GB → ?  
4. **Windows .NET 4.5** app, team wants CI/CD → ?  
5. **10-year-old cron on Linux**, single server → ?  
6. **Partner EDI FTP server** → ?  
7. **Experimental ML notebook** unused 18 months → ?

Suggested answers in `QUESTIONS.md`.

## Objectives

1. Use Migration Hub as portfolio tracker (conceptually)
2. Match transfer mechanism: **DataSync**, **Transfer Family**, **Snowcone/Snowball**, **Direct Connect**
3. Complete 7 Rs exercises without defaulting to “lift-and-shift”
4. Outline MGN cutover steps

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Validate

```bash
terraform output migration_hub_home_region
aws s3 ls "s3://$(terraform output -raw datasync_bucket)"
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

## Exam angles

- **Large one-time dataset, limited bandwidth** → Snowball/Snowmobile
- **Ongoing replication of servers** → **Application Migration Service (MGN)**
- **Database CDC** → **DMS** (not MGN alone)
- **Portfolio governance** → **Migration Hub** + **Application Discovery Service**