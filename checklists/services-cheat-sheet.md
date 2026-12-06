# SAP-C02 — When to Pick Which Service (One-Pager)

## Network & connectivity

| Need | Pick |
|------|------|
| Many VPCs, transitive routing | **Transit Gateway** |
| Two VPCs, few peers | VPC **Peering** |
| Private consume SaaS / partner service | **PrivateLink** (interface endpoint) |
| Service-to-service in VPC | **VPC Lattice** or internal ALB |
| Site-to-site on-prem | **Site-to-Site VPN** or **Direct Connect** |
| Central outbound internet | Shared **egress VPC** + NAT (minimize NAT count) |
| Global anycast static/API edge | **CloudFront** + **Route 53** |

## Compute

| Need | Pick |
|------|------|
| Steady VMs, lift-and-shift | **EC2** + **ASG** |
| Bursty / event code | **Lambda** |
| Containers, minimal K8s ops | **ECS Fargate** |
| Kubernetes required | **EKS** |
| Long batch | **AWS Batch** / **Spot** ASG |
| Windows SQL legacy short term | EC2 + **RDS Custom** (niche) |

## Integration & events

| Need | Pick |
|------|------|
| Buffered async work | **SQS** (+ DLQ) |
| Fan-out pub/sub | **SNS** |
| Event routing + schedules | **EventBridge** |
| Stream, replay, high throughput | **Kinesis** |
| Workflow orchestration | **Step Functions** |
| File transfer | **Transfer Family** / **DataSync** |

## API & user auth

| Need | Pick |
|------|------|
| Simple HTTP APIs | **API Gateway HTTP API** |
| Usage plans, API keys, older features | **API Gateway REST API** |
| User pools / OAuth mobile | **Cognito** |
| Machine-to-machine | IAM auth, Cognito client credentials, or **STS** |

## Data

| Need | Pick |
|------|------|
| Objects, backups, data lake | **S3** (+ Glacier classes) |
| POSIX shared files | **EFS** |
| Single-instance disk | **EBS** |
| OLTP SQL, HA | **Aurora** / **RDS** |
| Global SQL &lt;1s RPO | **Aurora Global Database** |
| Key-value, scale, spiky | **DynamoDB** |
| Warehouse analytics | **Redshift** / **Athena** on S3 |
| Cache | **ElastiCache** (Redis/Memcached) |

## Migration & modernization

| Need | Pick |
|------|------|
| Server replication cutover | **MGN** |
| Database CDC | **DMS** (+ **SCT** for convert) |
| Bulk data ship | **Snowball** / **Snowmobile** |
| Portfolio tracking | **Migration Hub** |
| Incremental file sync | **DataSync** |
| Strangler routing | **ALB rules** / **API Gateway** |

## Security & governance

| Need | Pick |
|------|------|
| Org-wide guardrails | **SCPs** (Organizations) |
| Encryption keys | **KMS** |
| Secrets rotation | **Secrets Manager** |
| Config parameters | **SSM Parameter Store** |
| Audit API calls | **CloudTrail** (org trail) |
| Threat detection | **GuardDuty** |
| Vuln / exposure | **Inspector** / **Security Hub** |

## Ops, reliability, DR

| Need | Pick |
|------|------|
| Metrics/alarms | **CloudWatch** |
| Distributed traces | **X-Ray** |
| DNS failover | **Route 53** health checks |
| Cross-region objects | **S3 CRR** |
| Pilot light / warm standby | Minimal DR stack + replicated data |
| Backup policies | **AWS Backup** |

## Cost

| Need | Pick |
|------|------|
| Alerts | **Budgets** |
| Rightsizing | **Compute Optimizer** |
| Commit discounts | **Savings Plans** / **RIs** |
| Tag enforcement | **SCPs** / tag policies |
| Anomaly detection | **Cost Anomaly Detection** |

## Tie-breakers on the exam

1. Satisfy **hard constraints** (compliance, RTO/RPO, region) first.  
2. Prefer **managed** over self-operated when ops overhead is a stated concern.  
3. Prefer **fewer moving parts** if requirements are met.  
4. Never disable **logging/security** to save cost unless stem explicitly allows (rare).