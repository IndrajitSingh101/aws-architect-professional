# Lab 05 — Self-check

1. App uses 100 identical m5.large 24/7 for a year. Best first cost lever?

2. Batch job can checkpoint and retry. How to cut compute cost ~70%?

3. S3 holds 200 TB rarely accessed after 30 days. Which features?

4. Finance says “tags incomplete.” What AWS capability enforces tags on create?

<details>
<summary>Answers</summary>

1. **Compute Savings Plans** (flexible) or EC2 Instance RIs if family locked. Rightsizing via Compute Optimizer first is also valid.  
2. **Spot Instances** (ASG / EMR / Batch / Fargate Spot / Karpenter).  
3. Lifecycle rules → IA / Glacier Instant / Deep Archive, or **Intelligent-Tiering**.  
4. **Service Control Policies** with `aws:RequestTag` / `aws:TagKeys` conditions, or CloudFormation Hooks / Config rules with remediation.
</details>
