# Lab 04 — CI/CD and Deployment Strategies

**Domain:** 2.2 Design for security and deployment  
**Time:** 45–60 min | **Est. cost if destroyed same day:** &lt; $1 (CodeBuild minutes)

## Theory (15 min)

### Deployment styles

| Strategy | Downtime | Rollback | Exam cue |
|----------|----------|----------|----------|
| **Rolling** | Minimal | redeploy previous task def | Default ECS/EKS/ASG |
| **Blue/green** | Near zero | shift traffic back | CodeDeploy on ALB/ECS/Lambda |
| **Canary** | Near zero | traffic % rollback | CodeDeploy, AppConfig, Route 53 weighted |
| **In-place** | Some | AMI rollback | CloudFormation stack updates |

### AWS CI/CD pieces

- **CodeCommit / GitHub / CodeConnections** — source
- **CodeBuild** — compile, test, container build
- **CodeDeploy** — hooks for blue/green (ECS, EC2, Lambda)
- **CodePipeline** — orchestration + approvals

### Blue/green on ECS (conceptual)

1. Build new image → push to ECR
2. Register new task definition revision
3. CodeDeploy creates **green** task set, runs health checks
4. Shift ALB listener weights from blue → green
5. Terminate blue after success

This lab deploys **S3 artifacts + CodeBuild + stub pipeline** so Terraform applies without a Git connection.

## What you build

```
 S3 artifacts (versioned)
        │
        ▼
 CodePipeline (stub: S3 → CodeBuild)
        │
        ▼
 CodeBuild project (inline buildspec, NO_SOURCE)
```

## Objectives

1. Run a CodeBuild project on demand
2. Explain blue/green vs rolling for a stateless API on ECS
3. List where manual approval fits in CodePipeline
4. Map deployment choice to RTO/Risk tolerance

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Validate

```bash
aws codebuild start-build --project-name "$(terraform output -raw codebuild_project)"
aws logs tail "/codebuild/$(terraform output -raw codebuild_project | sed 's/-hello-build//')" --follow
```

Optional pipeline (upload placeholder source first):

```bash
BUCKET="$(terraform output -raw artifacts_bucket)"
zip -q stub.zip README.md 2>/dev/null || echo lab | zip stub.zip -
aws s3 cp stub.zip "s3://$BUCKET/source.zip"
aws codepipeline start-pipeline-execution --name "$(terraform output -raw codepipeline_name)"
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

Empty the artifacts bucket if `force_destroy` fails on locked versions (rare with this config).

## Exam angles

- **Fast rollback with minimal risk** → blue/green or canary (not big-bang in-place)
- **Database schema change** → separate migration job; backward-compatible releases
- **Immutable infrastructure** → new AMI/task def, not SSH patch
- **Secrets in CI** → Secrets Manager/Parameter Store, not buildspec cleartext