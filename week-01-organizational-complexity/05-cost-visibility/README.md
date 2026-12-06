# Lab 05 — Cost Optimization & Visibility

**Domain:** 1.5 Cost optimization and visibility  
**Time:** 45–60 min | **Cost:** Budgets free tier; resources optional

## What you practice

1. Activate cost allocation tags (`Project`, `Environment`)
2. Create AWS Budget + anomaly awareness (reuse `shared/scripts/setup-budget-alert.sh`)
3. Tagging strategy document for a fictional enterprise
4. Terraform: intentionally “wasteful” vs “optimized” resource pair to compare in Cost Explorer after 24h (optional)

## Tagging taxonomy (memorize for exam)

| Tag | Purpose |
|-----|---------|
| `CostCenter` / `BusinessUnit` | Showback / chargeback |
| `Environment` | prod / staging / dev |
| `Application` | Map to service owner |
| `Owner` | Email / team |
| `DataClassification` | Security + retention |

## Purchase options decision tree

```
Stable 24/7 compute 1yr+  → Compute Savings Plans / RIs
Fault-tolerant batch      → Spot
Spiky / unknown           → On-Demand / Serverless
Stateful DB steady        → RI / Aurora Reserved
```

## Deploy optional demo

```bash
cd terraform && terraform init && terraform apply
# Review Cost Explorer filtered by tag Project=sap-c02-lab next day
terraform destroy -auto-approve
```
