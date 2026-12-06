# Lab 04 — Self-check

1. Zero-downtime ECS deploy; bad version must not receive production traffic until validated. Service?

2. Lambda alias `prod` uses weighted routing 90/10 for new version. Pattern name?

3. Pipeline must pause for security sign-off before prod deploy. CodePipeline feature?

4. Team wants infrastructure + app in one atomic release with drift detection. Tool vs CodePipeline alone?

5. ECR image scanning fails on CRITICAL CVE. Where to gate promotion before ECS deploy?

<details>
<summary>Answers</summary>

1. **AWS CodeDeploy** with blue/green deployment type on ECS (or manual duplicate service + ALB rule swap — CodeDeploy is the exam answer).  
2. **Canary deployment** (Lambda aliases + weighted aliases or CodeDeploy/Lambda traffic shifting).  
3. **Manual approval action** stage in CodePipeline.  
4. **CloudFormation** or **CDK/Terraform** stack change sets for infra; combine in pipeline with separate stages. CodePipeline orchestrates but doesn’t own IaC state.  
5. **CodeBuild** test phase, **ECR enhanced scanning** policy, or **CodePipeline** test action failing the pipeline before deploy stage.
</details>