# Lab 03 — Self-check

1. Team already runs production on Kubernetes with GitOps (Argo CD). AWS-native ECS is cheaper. Best recommendation?

2. Batch jobs run 2 hours nightly; steady web tier on Fargate. Where to run the batch jobs?

3. New deployment stays at 50% healthy; old tasks drain fine. Common ECS + ALB misconfiguration?

4. Containers need S3 access without static keys in the image. Pattern?

5. Why is this lab’s Fargate tasks in public subnets acceptable for study but often avoided in prod?

<details>
<summary>Answers</summary>

1. **EKS** — operational investment already sunk in Kubernetes; migration cost to ECS may exceed Fargate savings. Exam: match org skills and portability requirements.  
2. **AWS Batch** on Spot/EC2 or scheduled Fargate tasks if short; not a 24/7 ECS service.  
3. **Target group health check** port/path mismatch, security group blocking ALB → task traffic, or `minimumHealthyPercent`/`maximumPercent` deployment settings.  
4. **Task IAM role** (task role ARN in task definition) with least-privilege S3 policy; pull secrets from SSM/Secrets Manager via execution role.  
5. **Public IPs expose tasks to internet** if SG misconfigured; prod uses private subnets + NAT/endpoints and only ALB public. Study lab trades security layout for zero NAT cost.
</details>