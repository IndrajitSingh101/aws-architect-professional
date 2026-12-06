# Lab 01 — Multi-Region DR (S3 CRR + DR tiers)

**Domain:** 3.4 / 4.1 Continuity and migration  
**Time:** 60 min | **Est. cost if destroyed same day:** &lt; $0.50 (empty buckets + replication metrics)

## Theory (15 min)

### DR strategies (increasing readiness/cost)

| Strategy | RPO | RTO | What runs in DR region |
|----------|-----|-----|------------------------|
| **Backup & restore** | Hours–days | Hours–days | Backups only |
| **Pilot light** | Minutes–hours | Hours | Core data + minimal compute (DB replica, AMIs) |
| **Warm standby** | Minutes | Minutes–hours | Scaled-down full stack, ready to scale |
| **Hot / active-active** | Near zero | Near zero | Full traffic or dual write |

**RPO** = max acceptable data loss. **RTO** = max acceptable downtime.

### Data replication building blocks

- **S3 CRR** — async object replication (versioning required)
- **Aurora Global Database** — sub-minute cross-region replication (theory; expensive to lab)
- **DynamoDB global tables** — multi-master replication
- **Route 53** — health checks + failover routing

## Architecture

```
 us-east-1                          us-west-2
 ┌─────────────────┐   CRR (async)   ┌─────────────────┐
 │ S3 primary      │ ──────────────► │ S3 replica      │
 │ versioning=ON   │                 │ versioning=ON   │
 └─────────────────┘                 └─────────────────┘
```

## Objectives

1. Enable cross-region replication with correct IAM trust
2. Upload an object and verify replica (allow replication lag)
3. Map a pilot-light design for a 3-tier app using S3 + RDS read replica concepts
4. Explain when active-active is worth the complexity

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Validate

```bash
PRIMARY="$(terraform output -raw primary_bucket)"
echo "dr-test" | aws s3 cp - "s3://$PRIMARY/proof.txt"
sleep 30
aws s3 ls "s3://$(terraform output -raw replica_bucket)/proof.txt" --region "$(terraform output -raw secondary_region)"
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

Delete **replica bucket first** if destroy ordering issues occur (both use `force_destroy`).

## Exam angles

- **Lowest RPO for objects** → CRR + versioning; not snapshot-only
- **Regulatory data residency** → CRR **within** compliant regions; block cross-border
- **Regional outage** → Route 53 failover + warm standby stack
- **Cost control** → pilot light vs hot standby trade-off