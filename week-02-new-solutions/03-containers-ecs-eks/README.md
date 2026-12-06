# Lab 03 — Containers: ECS Fargate (EKS theory)

**Domain:** 2.1 Design scalable and elastic solutions  
**Time:** 75 min | **Est. cost if destroyed same day:** ~$2–5 (ALB + Fargate vCPU/memory)

## Theory (15 min)

| Option | When to choose |
|--------|----------------|
| **ECS on Fargate** | AWS-native scheduling, minimal cluster ops, good for most microservices |
| **ECS on EC2** | Need GPU, custom AMI, or cheapest sustained compute (Spot) |
| **EKS** | Kubernetes APIs required, multi-cloud K8s tooling, large platform teams |

**This lab deploys ECS Fargate only.** EKS control plane costs ~$0.10/hour per cluster — study EKS via diagrams and exam scenarios, not a running cluster.

### ECS core concepts

- **Cluster** — logical grouping
- **Task definition** — container image, CPU/mem, logging
- **Service** — maintains `desired_count`, rolling deployments, load balancer registration
- **Fargate** — serverless compute; no EC2 to patch

## Architecture

```
 Internet → ALB (2 public subnets) → ECS Service (desired_count=1)
                                        └── Fargate task: nginx:stable-alpine
```

Public IPs on tasks avoid NAT Gateway (study trade-off: production often uses private subnets + NAT or VPC endpoints).

## Objectives

1. Deploy Fargate service behind ALB
2. Force new deployment and observe rolling update
3. Compare ECS vs EKS operational burden
4. Sketch how CodeDeploy blue/green would attach to an ECS service

## Deploy

```bash
cd terraform
terraform init && terraform apply
curl "http://$(terraform output -raw alb_dns_name)"
```

## Validate

```bash
aws ecs update-service \
  --cluster "$(terraform output -raw cluster_name)" \
  --service "$(terraform output -raw service_name)" \
  --force-new-deployment
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

Fargate tasks bill per second; **destroy when done**.

## EKS (theory-only checklist)

- Managed node groups vs Fargate profiles vs self-managed nodes
- IRSA for pod IAM roles
- Cluster autoscaler / Karpenter for scale-out
- **When exam picks EKS:** existing K8s manifests, Helm charts, CNCF tooling, multi-cloud

## Exam angles

- **No cluster management** → Fargate
- **Blue/green on ECS** → CodeDeploy deployment controller on service
- **Service discovery** → AWS Cloud Map
- **Secrets** → Secrets Manager/SSM via task execution role + `secrets` in task definition