# Domain 2 — Design for New Solutions Scenarios

## Scenario 2.1 — Global static site

Marketing needs **low latency worldwide** for 5 GB of static assets, HTTPS, DDoS protection, occasional traffic spikes.

**Best design?**

A. Single EC2 in us-east-1  
B. S3 origin + CloudFront + ACM certificate + AWS Shield Standard  
C. EFS + NAS mount on EC2  
D. RDS Multi-AZ  

<details>
<summary>Answer</summary>

**B** — **CloudFront** edge + S3; Shield Standard included.
</details>

## Scenario 2.2 — FIFO ordering

Order events must be processed **exactly once per order ID** in sequence per customer.

**Queue choice?**

A. Standard SQS  
B. **FIFO SQS** with content-based deduplication or dedup ID  
C. SNS only  
D. EventBridge without consumers  

<details>
<summary>Answer</summary>

**B** — **FIFO** provides ordering + dedup semantics (with idempotent workers still best practice).
</details>

## Scenario 2.3 — Blue/green ECS

Zero downtime deploy for ECS service behind ALB; instant rollback if health checks fail.

**Service?**

A. Rolling update only  
B. **CodeDeploy** blue/green on ECS  
C. SSH to container  
D. Stop all tasks then start  

<details>
<summary>Answer</summary>

**B** — **CodeDeploy** manages traffic shifting and rollback on ECS.
</details>

## Scenario 2.4 — Session stickiness

Stateless web tier except shopping cart in memory on instances during migration.

**Immediate mitigation before refactor?**

A. ALB **sticky sessions** + plan move cart to ElastiCache/DynamoDB  
B. Turn off health checks  
C. Single larger instance  
D. Delete ASG  

<details>
<summary>Answer</summary>

**A** — Stickiness is temporary bridge; shared store is target architecture.
</details>

## Scenario 2.5 — Storage lifecycle

Log bucket grows 5 TB/month; analytics after 90 days; delete after 7 years.

**S3 features?**

A. Standard only  
B. Lifecycle transitions to IA/Glacier + expiration at 7 years + optional Intelligent-Tiering for unknown prefixes  
C. EBS snapshots  
D. Instance store  

<details>
<summary>Answer</summary>

**B** — **Lifecycle** rules match tiering + retention policy.
</details>

## Scenario 2.6 — API auth

Mobile app needs OAuth2, throttling per API key, and usage plans for partners.

**API layer?**

A. HTTP API only  
B. **REST API Gateway** with Cognito authorizer / usage plans / API keys  
C. NLB TLS passthrough only  
D. RDP  

<details>
<summary>Answer</summary>

**B** — **REST API** features for usage plans and richer auth (HTTP API has grown but exam still cites REST for usage plans historically — verify stem; if "usage plans" explicit → REST).
</details>