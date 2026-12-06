# Lab 02 — Self-check

1. Oracle ERP with stored procedures; target is AWS with minimal rewrite. Migration path?

2. Read-heavy reporting on production Aurora MySQL; writers saturated. First scaling step?

3. DynamoDB table needs multi-region active-active writes. Feature?

4. RPO 5 minutes for on-prem SQL Server; hybrid link exists. Service combo?

5. Why is `enable_rds=false` the default in this lab?

<details>
<summary>Answers</summary>

1. **AWS DMS** for data + **AWS SCT** for schema assessment; consider **RDS Custom** or re-platform to Aurora PostgreSQL with conversion (not lift-and-shift to DynamoDB).  
2. **Aurora read replica(s)** or reader endpoint; cache hot data in ElastiCache if appropriate.  
3. **DynamoDB global tables** (version 2019+ with multi-master replication).  
4. **AWS DMS** continuous replication (CDC) over VPN/Direct Connect; possibly full load first.  
5. **RDS bills hourly** even idle; study focus is decision patterns — use DynamoDB for cheap hands-on.
</details>