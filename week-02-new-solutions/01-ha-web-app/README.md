# Lab 01 — Highly Available Multi-AZ Web Application

**Domain:** 2.3 Design high-performing and resilient solutions  
**Time:** 60–75 min | **Est. cost if destroyed same day:** ~$1–3 (ALB hourly + t4g.nano)

## Theory (10 min)

A **stateless web tier** scales horizontally behind an **Application Load Balancer**. Spread instances across **multiple Availability Zones** so loss of one AZ does not take the service down.

| Component | Role |
|-----------|------|
| ALB | Layer-7 load balancing, health checks, multi-AZ |
| ASG | Maintains desired capacity, replaces unhealthy instances |
| Launch template | Golden AMI + user data, versioning |
| Public subnets + IGW | No NAT Gateway (cost-safe lab pattern) |

For production you often add: private subnets for app/DB, NAT or VPC endpoints, RDS Multi-AZ, CloudFront, WAF.

## Architecture

```
                    Internet
                        │
                        ▼
              ┌─────────────────┐
              │  ALB (2 AZs)    │
              └────────┬────────┘
                       │
         ┌─────────────┴─────────────┐
         ▼                           ▼
   Public Subnet AZ-a           Public Subnet AZ-b
   ┌──────────────┐             ┌──────────────┐
   │ ASG instance │             │ ASG instance │
   │ (httpd)      │             │ (httpd)      │
   └──────────────┘             └──────────────┘
```

- VPC `10.50.0.0/16`, two public subnets (no NAT)
- ASG: min=1, max=2, desired=1 (scale up manually to see multi-AZ)
- Instance type: `t4g.nano` (Amazon Linux 2023 ARM)

## Objectives

1. Deploy ALB + ASG across two AZs
2. Verify health checks and HTTP response
3. Terminate an instance and watch ASG replace it
4. Explain when to use NLB vs ALB vs CloudFront

## Deploy

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Set allowed_cidr to YOUR_IP/32 for tighter security
terraform init && terraform apply
```

## Validate

```bash
curl "$(terraform output -raw alb_url)"
# Refresh to see instance ID change after termination
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name "$(terraform output -raw asg_name)" \
  --desired-capacity 2
```

Open the ALB URL in a browser; refresh after scaling to see different instance IDs.

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
# or: terraform destroy -auto-approve
```

**Always destroy** — ALB and even nano instances accrue cost if left overnight.

## Exam angles

- **HA without single point of failure** → multi-AZ ASG + ALB health checks (not single EC2)
- **Session stickiness** → ALB sticky sessions or external session store (ElastiCache, DynamoDB)
- **Cost vs HA** → single-AZ cheaper; production web tier still multi-AZ
- **SSL** → ACM cert on ALB; avoid TLS termination on instances when possible
- **No NAT in this lab** → exam may ask private subnets + NAT/endpoints for outbound patches