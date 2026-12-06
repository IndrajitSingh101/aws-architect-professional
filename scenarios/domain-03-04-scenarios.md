# Domains 3 & 4 — Improve, Migrate, Modernize Scenarios

## Scenario 3.1 — Rightsizing signal

CloudWatch shows EC2 **CPU max 8%** for 30 days; memory 40% on M5.xlarge burstable workloads with credit exhaustion alerts.

**First action?**

A. Upgrade to M5.2xlarge  
B. **Compute Optimizer** recommendation + move to right-sized Graviton or T family with credits understood  
C. Add second NAT Gateway  
D. Disable monitoring  

<details>
<summary>Answer</summary>

**B** — **Rightsizing** before buying more capacity; consider **T-family** credit model or Graviton savings.
</details>

## Scenario 3.2 — Log investigation

Security incident: find all `AssumeRole` to a compromised role across 20 accounts in last 24h.

**Fastest path?**

A. SSH to each instance  
B. **CloudTrail Lake** or centralized CloudTrail S3 + **Athena** / CloudWatch Logs Insights org trail  
C. Delete VPC Flow Logs  
D. Turn off MFA  

<details>
<summary>Answer</summary>

**B** — Central **org trail** + query tooling.
</details>

## Scenario 4.1 — VMware estate

200 VMs on vSphere; minimal refactor; replication before cutover.

**Primary service?**

A. DataSync only  
B. **AWS Application Migration Service (MGN)**  
C. Snowmobile for each VM  
D. Manual copy with USB  

<details>
<summary>Answer</summary>

**B** — **MGN** for continuous block-level replication of servers.
</details>

## Scenario 4.2 — SQL Server to Aurora

Windows SQL Server stored procedures; near-zero downtime cutover to Aurora PostgreSQL.

**Tool pair?**

A. MGN only  
B. **AWS SCT** + **AWS DMS** (CDC)  
C. Glacier restore  
D. Route 53 health check only  

<details>
<summary>Answer</summary>

**B** — **SCT** converts schema; **DMS** replicates data with CDC.
</details>

## Scenario 4.3 — Strangler

Monolith endpoint `/billing` must move to new Lambda service without changing public URL.

**Pattern?**

A. Big-bang rewrite  
B. **ALB path rule** or API Gateway routing: `/billing` → new service, default → legacy  
C. New domain only  
D. Stop legacy first  

<details>
<summary>Answer</summary>

**B** — **Strangler fig** routing at edge.
</details>

## Scenario 4.4 — Observability SLO

SLO: 99.9% availability for checkout. Error budget burning on 5xx from dependency timeouts.

**Best improvement?**

A. Hide errors in UI  
B. **Circuit breaker**, timeouts, async decoupling, alarms on **SLI** (success rate/latency)  
C. Remove health checks  
D. Single-AZ database  

<details>
<summary>Answer</summary>

**B** — **Resilience patterns** + measure SLIs; align with Well-Architected Reliability.
</details>