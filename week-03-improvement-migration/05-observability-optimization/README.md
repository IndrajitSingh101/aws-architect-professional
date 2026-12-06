# Lab 05 — Observability and Continuous Optimization

**Domain:** 3.1 / 3.2 Operate and improve solutions  
**Time:** 60 min | **Est. cost:** &lt; $0.50

## Theory (10 min)

**Operational excellence** on SAP questions often maps to:

| Signal | AWS tools |
|--------|-----------|
| Metrics | CloudWatch metrics, EMF, custom namespaces |
| Logs | CloudWatch Logs, Logs Insights, subscription filters |
| Traces | X-Ray (with Lambda/API GW/ALB integration) |
| Alarms & incidents | CloudWatch alarms → SNS → Chatbot/PagerDuty |
| Cost | Cost Explorer, CUR, Compute Optimizer |

### Well-Architected review loop

1. Measure (SLI/SLO)
2. Alarm on symptoms (customer-facing) not only causes
3. Automate remediation (SSM, Lambda, Auto Scaling)
4. Right-size (Compute Optimizer, Graviton, Savings Plans)

## Architecture

```
 Lambda (demo) ──► CloudWatch Logs (3-day retention)
        │
        ├── metrics: Errors, Duration
        │
        ▼
   Alarms ──► SNS topic (optional email subscription)
        │
        ▼
 CloudWatch Dashboard (metrics + Logs Insights widget)
```

## Objectives

1. Read Lambda metrics and logs in one dashboard
2. Trigger an error alarm by toggling `FAIL_RATE`
3. Explain anomaly detection vs static thresholds
4. Name three **performance** improvements for an over-provisioned ASG

## Deploy

```bash
cd terraform
terraform init && terraform apply
# Optional: terraform apply -var='alarm_email=you@example.com'  # confirm SNS email
```

## Validate

```bash
FN="$(terraform output -raw lambda_function_name)"
aws lambda invoke --function-name "$FN" /tmp/out.json

# Simulate errors (update env then invoke several times):
aws lambda update-function-configuration --function-name "$FN" \
  --environment "Variables={FAIL_RATE=high}"
for i in $(seq 1 10); do aws lambda invoke --function-name "$FN" /tmp/out.json || true; done
```

Open **CloudWatch → Dashboards →** `sap-observe-dashboard` (or output name).

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

## Exam angles

- **Proactive scaling** → target tracking on ALB request count / SQS depth
- **Audit API usage** → CloudTrail + CloudWatch Logs Insights
- **Cross-account visibility** → OAM (Observability Access Manager)
- **Cost anomaly** → AWS Budgets + Cost Anomaly Detection