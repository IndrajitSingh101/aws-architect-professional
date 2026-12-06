# Lab 05 — Data Storage Patterns (S3, EFS, EBS)

**Domain:** 2.4 Design cost-optimized and durable storage  
**Time:** 60 min | **Est. cost if destroyed same day:** &lt; $1 (EFS has minimum storage charges — **destroy ASAP**)

## Theory (10 min)

| Need | Service |
|------|---------|
| Object storage, static assets, backups | **S3** (+ Glacier classes) |
| Shared POSIX file system across many EC2/containers | **EFS** |
| Block storage for single-instance database | **EBS** |

### S3 levers

- **Versioning** — protect against accidental delete/overwrite
- **Lifecycle** — automate transitions and expiration
- **Intelligent-Tiering** — unknown or changing access patterns
- **Replication** (CRR/SRR) — DR and latency (see Week 3 lab)

### EFS notes

- Scales automatically; pay for stored data
- Use **lifecycle to IA** for infrequent access
- Mount targets per AZ for HA

## Architecture

```
 S3 bucket (versioning + lifecycle + intelligent tiering)
 EFS (encrypted, IA lifecycle) + mount target in one public subnet (lab)
 Optional: 1 GB encrypted gp3 EBS (create_ebs_example=true)
```

## Objectives

1. Configure S3 lifecycle and Intelligent-Tiering
2. Explain when EFS beats EBS vs S3
3. Estimate cost impact of leaving EFS running
4. Choose storage class for regulatory 7-year archive with rare retrieval

## Deploy

```bash
cd terraform
terraform init && terraform apply
# Optional EBS demo:
# terraform apply -var="create_ebs_example=true"
```

## Validate

```bash
aws s3api list-bucket-intelligent-tiering-configuration --bucket "$(terraform output -raw s3_bucket_name)"
aws efs describe-file-systems --file-system-id "$(terraform output -raw efs_id)"
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

**EFS billing continues until file system is deleted.** Do not leave this lab running over a weekend.

## Exam angles

- **Random access to objects with ms latency** → S3 Standard (not Glacier Deep Archive)
- **Shared WordPress uploads across ASG** → EFS or S3
- **Boot volume for EC2** → EBS; **instance store** = ephemeral high IOPS
- **Compliance WORM** → S3 Object Lock
- **Minimize ops for unknown access** → Intelligent-Tiering