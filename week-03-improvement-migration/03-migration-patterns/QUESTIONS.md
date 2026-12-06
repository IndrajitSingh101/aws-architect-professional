# Lab 03 — Self-check

## 7 Rs workshop answers

1. PHP monolith → **Rehost** (MGN) or **Replatform** (containers); refactor only if product strategy demands.  
2. SAP on VMware → **Relocate** / **Rehost** on right-sized EC2 with license care; rarely refactor first.  
3. Static site → **Rehost** to S3 + CloudFront or **Repurchase** (SaaS CMS).  
4. .NET 4.5 → **Replatform** on Windows EC2/RDS + **Refactor** gradually to .NET Core/Lambda.  
5. Cron server → **Rehost** then **Refactor** to EventBridge + Lambda/Step Functions.  
6. EDI FTP → **Replatform** to **Transfer Family** + S3.  
7. Unused ML → **Retire**.

## Scenario questions

1. 800 TB data center exit in 90 days; 1 Gbps link. Best transfer approach?

2. Hundreds of VMware VMs; RTO hours; test cutover required. Service?

3. Heterogeneous: Oracle → Aurora PostgreSQL. Tools?

4. Company wants application portfolio dashboard during migration. Service?

5. Lift-and-shift complete but cloud spend is higher than on-prem. Next improvement pass pillar?

<details>
<summary>Expanded answers (scenarios 1–5)</summary>

1. **AWS Snowball Edge / Snowmobile** (or multiple Snowball devices) plus **DataSync** for incremental — 1 Gbps alone cannot finish 800 TB in 90 days.  
2. **AWS Application Migration Service (MGN)** with test and cutover instances.  
3. **AWS DMS** + **AWS SCT** for schema conversion and ongoing replication.  
4. **AWS Migration Hub** (aggregates MGN, DMS, partners).  
5. **Cost Optimization** and **Performance Efficiency** — rightsizing, modernize licenses, remove over-provisioned lift-and-shift.
</details>