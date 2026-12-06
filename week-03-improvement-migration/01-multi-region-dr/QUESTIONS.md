# Lab 01 — Self-check

1. RPO 15 minutes for static assets in S3; primary region total loss. This lab covers what gap vs full DR?

2. Aurora primary in us-east-1; need RPO &lt; 1 second for DB. Service/feature?

3. Pilot light in secondary region: which resources are typically **always on**?

4. Active-active across two regions for HTTP API; sticky sessions cause problems. Mitigation?

5. S3 CRR delete marker replicates. Application requirement: accidental delete recoverable 30 days. Features?

<details>
<summary>Answers</summary>

1. **Data plane for objects** only — still need compute DNS failover, runbooks, and possibly RDS/Aurora/Dynamo replication for app data.  
2. **Aurora Global Database** (or cross-region read replica with promoted failover for higher RPO).  
3. **Database replica or replicated data store**, **AMIs/container images in ECR**, **Route 53 health checks**, minimal IAM/network skeleton — app servers off or minimal.  
4. **Stateless app tier** + shared session store (ElastiCache, DynamoDB) or no stickiness; Route 53 latency/weighted routing.  
5. **Versioning** + **MFA Delete** or Object Lock; lifecycle for noncurrent versions.
</details>