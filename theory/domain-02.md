# Domain 2 — Design for New Solutions (29%)

Largest domain. Greenfield design with explicit non-functionals: deployment, continuity, security, reliability, performance, cost.

## 2.1 Deployment strategy

- **IaC:** CloudFormation / Terraform / CDK — exam is CFN-flavored but concepts transfer
- **CI/CD:** CodePipeline, CodeBuild, CodeDeploy; GitOps patterns
- **Strategies:** rolling, blue/green, canary, feature flags
- **SSM:** Patch Manager, Parameter Store, Session Manager (no SSH bastions)
- Prefer managed services to reduce undifferentiated ops

## 2.2 Business continuity

Same DR table as Domain 1, applied to *new* designs:

- Route 53 health checks + failover / latency / geolocation / weighted
- Cross-Region replication (S3 CRR, Aurora Global, DynamoDB Global Tables)
- Automated backup (AWS Backup) with vaults + vault lock for compliance

## 2.3 Security controls (design-time)

- Least-privilege IAM roles (no long-lived access keys on EC2 → instance profiles)
- VPC endpoints for S3/DynamoDB (gateway) and interface endpoints for others
- WAF + Shield (Standard free; Advanced for DDoS + cost protection)
- Secrets Manager / SSM Parameter Store for credentials
- Encryption everywhere; ACM for TLS certs

## 2.4 Reliability

- Multi-AZ by default for stateful services (RDS, ALB targets)
- Auto Scaling (target tracking, step, scheduled)
- Decouple with SQS / SNS / EventBridge / Kinesis
- Idempotency, retries with backoff, DLQs
- Chaos / fault injection (FIS) awareness

## 2.5 Performance

| Need | Typical answer |
|------|----------------|
| Global static content | CloudFront + S3 |
| Global dynamic low latency | CloudFront + Regional APIs / Global Accelerator |
| Read-heavy DB | Read replicas / ElastiCache / DAX |
| High IOPS disk | io2 Block Express / gp3 tuned |
| Millisecond key-value | DynamoDB (+ DAX) |
| HPC / high throughput | Placement groups, EFA, enhanced networking |

## 2.6 Cost (design-time)

- Right-size from day one; use Spot for fault-tolerant workers
- S3 storage classes + lifecycle
- Graviton where supported
- Serverless when spiky/idle-heavy

## Exam trade-off language

When two answers “work,” pick the one that best matches **stated constraints** (RTO, compliance, ops skill, budget). Ignore your favorite tech if it violates a constraint.
