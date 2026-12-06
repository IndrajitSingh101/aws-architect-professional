# Lab 02 — Database Strategies

**Domain:** 3.3 / 4.2 Data migration and modernization  
**Time:** 60 min (theory-heavy) | **Est. cost:** DynamoDB pennies; **RDS ~$12+/mo if left on**

## Theory (20 min)

### Choose the engine

| Workload | Typical choice |
|----------|----------------|
| Relational OLTP, complex joins | RDS / Aurora |
| Global low-latency key-value | DynamoDB + global tables |
| Analytics | Redshift, Athena + S3 |
| Caching | ElastiCache |

### Migration & HA patterns (know for exam)

- **DMS** — homogeneous/heterogeneous replication, CDC to AWS
- **SCT** — schema conversion Oracle/SQL Server → Aurora PostgreSQL
- **Read replica** — offload reads; promote for DR (manual or automated)
- **Aurora Global Database** — 1-second cross-region replication, managed failover
- **DynamoDB PITR + on-demand backup** — point-in-time restore

### This lab

- **DynamoDB** table (on-demand, PITR, SSE) — always deployed
- **RDS MySQL** `db.t4g.micro` — **disabled** (`enable_rds=false`)

## Objectives

1. Compare when exam picks Aurora vs RDS vs DynamoDB
2. Describe DMS full load + CDC migration cutover steps
3. Explain read replica vs Aurora Global for DR
4. Enable RDS only for a short hands-on window if needed

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

Optional RDS (destroy same day):

```bash
terraform apply -var="enable_rds=true"
```

## Validate

```bash
aws dynamodb put-item \
  --table-name "$(terraform output -raw dynamodb_table_name)" \
  --item '{"pk":{"S":"order#1"},"sk":{"S":"meta"},"status":{"S":"OPEN"}}'
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

If RDS was enabled, confirm snapshot skip and instance deleted in RDS console.

## Exam angles

- **Unpredictable traffic spikes** → DynamoDB on-demand
- **Strong relational integrity** → Aurora/RDS (not DynamoDB alone)
- **Zero-downtime cutover** → DMS CDC + brief read-only window
- **Cross-region DR for SQL** → Aurora Global or cross-region read replica promotion