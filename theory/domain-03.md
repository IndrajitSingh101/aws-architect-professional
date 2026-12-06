# Domain 3 — Continuous Improvement for Existing Solutions (25%)

You inherit a running system. Questions focus on **what to change** given symptoms: cost spike, latency, outages, audit findings.

## Improvement lenses (Well-Architected)

| Pillar | Typical improvement |
|--------|---------------------|
| Operational Excellence | IaC, runbooks, CI/CD, observability |
| Security | Least privilege, encryption, GuardDuty, private subnets |
| Reliability | Multi-AZ, backups, decoupling, health checks |
| Performance Efficiency | Caching, right DB, CDN, async |
| Cost Optimization | Rightsizing, SP/RI/Spot, storage tiers, idle cleanup |
| Sustainability | Graviton, higher utilization, managed services |

## Operational improvements

- CloudWatch metrics/logs/alarms → dashboards → composite alarms
- X-Ray / ADOT for tracing
- SSM automation documents for remediations
- AWS Config rules → auto-remediation via Lambda/SSM

## Security improvements

- Replace access keys with IAM roles / Identity Center
- Move public S3 → Block Public Access + OAI/OAC via CloudFront
- Enable MFA delete / Object Lock where needed
- Centralize findings in Security Hub

## Performance improvements

- Add CloudFront / ElastiCache / read replicas
- Move chatty sync calls to SQS/EventBridge
- Aurora / DynamoDB instead of oversized single RDS

## Reliability improvements

- Multi-AZ RDS, ALB across AZs
- Auto Scaling + capacity providers (ECS)
- Multi-Region only when RTO/RPO demand it

## Cost improvements

- Compute Optimizer recommendations
- S3 Intelligent-Tiering / lifecycle
- Delete unused EBS / EIPs / idle LBs (Trusted Advisor)
- Savings Plans after stable baseline

## Exam tip

Look for the **bottleneck named in the stem**. Don’t redesign the whole system if “add a cache” solves the latency SLA.
