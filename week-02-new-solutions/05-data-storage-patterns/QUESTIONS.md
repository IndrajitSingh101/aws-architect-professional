# Lab 05 — Self-check

1. Analytics team reads 10% of a 500 TB bucket monthly; access pattern unpredictable. Cheapest S3 approach?

2. Three AZs of ECS tasks need read/write shared `/uploads`. EBS vs EFS vs S3?

3. Regulatory requirement: objects immutable for 7 years, legal hold per object. Feature?

4. Nightly backups must be recoverable from accidental admin delete in primary region. Minimal add-on?

5. Boot volume needs 20k IOPS predictable latency on a single database instance. Volume type?

<details>
<summary>Answers</summary>

1. **S3 Intelligent-Tiering** (or lifecycle with monitoring — IT is simpler for unknown patterns).  
2. **EFS** for POSIX mount; **S3** if app can use object API; **EBS** only attaches to one instance (Multi-Attach io2 limited use case).  
3. **S3 Object Lock** (Compliance or Governance mode) with legal hold.  
4. **S3 Versioning + MFA Delete** and **cross-region replication** or separate locked account (SRA).  
5. **io2/io2 Block Express** EBS (exam: provisioned IOPS SSD); instance store if ephemeral acceptable.
</details>