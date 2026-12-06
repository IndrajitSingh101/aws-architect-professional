# Timed Scenario Workshops (Exam Pacing)

**Target:** 5 scenarios × ~20 minutes each ≈ 100 minutes (leave buffer for review).

For each question, pick the **BEST** answer(s) where noted. Read the stem twice: underline **constraints** (RTO, cost, compliance, team skills).

---

## Scenario 1 — Multi-account retail platform

A retailer runs **80 AWS accounts** under Organizations. Security mandates:

- Prod workloads only in `us-east-1` and `eu-west-1`
- Developers cannot disable GuardDuty or CloudTrail
- S3 buckets must be encrypted and block public access

The platform team wants **shared VPC egress** and **on-prem** connectivity via Direct Connect in the **Network account**.

**Question (multi-select):** Which TWO implementations satisfy guardrails with least ongoing ops? (Choose 2)

A. SCPs with `Deny` on `guardduty:StopMonitoring` and `cloudtrail:DeleteTrail`  
B. SCP allowing all actions except `s3:*` in prod  
C. Centralized egress VPC with TGW attachments; spoke VPCs without internet gateways  
D. VPC peering mesh between all 80 accounts  
E. AWS Firewall Manager policies for WAF rule groups in prod accounts  

<details>
<summary>Answer & rationale</summary>

**A + C** (E is plausible but WAF alone doesn't solve egress/on-prem or disable-monitoring threats).

- **A:** SCPs are the correct layer for **preventing** security service disruption org-wide.  
- **C:** Hub egress + TGW scales; removes per-VPC NAT sprawl and supports DX in network account.  
- **B:** Too blunt; blocks legitimate S3 use.  
- **D:** Peering doesn't scale to 80 accounts and isn't transitive.  
- **E:** Helpful for WAF consistency but doesn't address DX, egress centralization, or GuardDuty/CloudTrail tampering by itself.
</details>

---

## Scenario 2 — Greenfield mobile backend

Startup expects **spiky traffic** (10× during sports events), **global users**, team is **5 engineers**, budget is tight. API is REST + JWT auth; data is mostly key-value sessions and leaderboards.

**Question:** Which architecture is the BEST starting point?

A. Multi-AZ Aurora + EC2 ASG + ALB + ElastiCache  
B. API Gateway HTTP API + Lambda + DynamoDB on-demand + CloudFront for static assets  
C. EKS cluster with 3 m5.xlarge nodes + RDS PostgreSQL Multi-AZ  
D. Single large EC2 with MySQL and manual scaling  

<details>
<summary>Answer & rationale</summary>

**B** — Matches **variable load**, small team (serverless ops), pay-per-use. Exam: “spiky + small team” → API GW + Lambda + DynamoDB.

A/Aurora viable at scale but higher baseline cost and ops. C is heavy ops. D is not HA or scalable.
</details>

---

## Scenario 3 — ERP migration weekend

On-prem **Oracle ERP** (4 TB DB, 12 app servers). Requirement: **RPO &lt; 15 minutes**, **RTO &lt; 4 hours**, cutover in one maintenance window. Network: 500 Mbps to AWS.

**Question (multi-select):** Which THREE actions should be in the plan? (Choose 3)

A. AWS MGN for app servers with test cutovers  
B. AWS DMS full load + CDC to Aurora PostgreSQL after SCT conversion  
C. Snowball Edge for initial 4 TB database seed only, then DMS CDC  
D. Lift-and-shift Oracle onto EC2 without replication  
E. Migration Hub to track wave status  

<details>
<summary>Answer & rationale</summary>

**A + C + E** (or **A + B + E** if strategic decision is migrate DB to Aurora — stem says Oracle ERP so **heterogeneous** path B is common on SAP exams).

- **A:** MGN for servers with rehearsal cutovers.  
- **C / B:** Large DB + tight RPO → bulk transfer + **CDC** (DMS). B if re-platform to Aurora; C seeds bulk then CDC.  
- **D:** No replication → cannot meet RPO.  
- **E:** Portfolio tracking / governance.
</details>

---

## Scenario 4 — DR region failover

Active stack in `us-east-1`: Route 53 health checks, ALB + ECS Fargate, Aurora MySQL **Multi-AZ**, S3 static assets. Leadership wants **regional failure** survival with **RPO 1 hour**, **RTO 2 hours** for API.

**Question:** What is the MOST appropriate DR pattern?

A. Backup and restore from weekly AMIs  
B. Pilot light in `us-west-2` with Aurora cross-region replica + S3 CRR + minimal ECS capacity  
C. Hot standby: full duplicate stack always at 100% traffic in two regions  
D. S3 versioning only  

<details>
<summary>Answer & rationale</summary>

**B** — **Pilot light / warm elements**: cross-region **Aurora replica** (or Global DB if sub-hour RPO), **S3 CRR**, Route 53 failover, scale ECS in DR on runbook. Meets ~1h RPO / 2h RTO without full dual-stack cost.

A fails RPO/RTO. C overkill unless business demands near-zero RTO. D is data-only.
</details>

---

## Scenario 5 — Performance regression after launch

After go-live, **p99 latency** doubled on checkout API. ALB healthy targets fine. RDS CPU 30%. DynamoDB throttling metrics flat. Recent change: added **synchronous call** to legacy fraud service on-prem over VPN.

**Question (multi-select):** Which TWO changes BEST address latency while reducing coupling? (Choose 2)

A. Increase RDS instance size to 2×  
B. Move fraud check to **async SQS + Lambda** with idempotent order state machine  
C. Add **ElastiCache** in front of RDS  
D. Place **API Gateway** caching on GET checkout status  
E. Use **EventBridge** to emit `OrderSubmitted` and complete fraud check before fulfillment step  

<details>
<summary>Answer & rationale</summary>

**B + E** — Decouple synchronous on-prem dependency; **Step Functions** or saga for fulfillment after async fraud.

A/C don't fix VPN synchronous path. D helps reads, not write checkout path blocked on fraud.
</details>

---

## Scenario 6 — Cost crisis

CFO demands **30% AWS spend reduction** in 90 days without security regression. Current state: oversized M5 ASGs, **3 NAT Gateways per VPC** × 12 VPCs, unused EBS snapshots, no Savings Plans.

**Question:** What is the BEST ordered approach?

A. Delete all snapshots → disable CloudTrail → shrink instances  
B. Compute Optimizer + rightsizing → centralize egress NAT → Savings Plans after baseline stable → lifecycle snapshots  
C. Move everything to Lambda regardless of workload  
D. Turn off Multi-AZ on all databases immediately  

<details>
<summary>Answer & rationale</summary>

**B** — Exam-safe cost program: **measure/rightsizing**, **architectural fixes** (NAT consolidation/TGW egress), **commitments** after steady state, **snapshot lifecycle** — without disabling security (A) or reckless DB changes (D).
</details>

---

## Debrief template

After each scenario, write:

1. **Pillar** (Ops, Security, Reliability, Performance, Cost, Sustainability)  
2. **Why wrong answers tempt you**  
3. **One AWS doc/service** you'd verify in real life