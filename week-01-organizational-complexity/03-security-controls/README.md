# Lab 03 — Security Controls Baseline

**Domain:** 1.2 Prescribe security controls  
**Time:** 60–75 min | **Est. cost:** < $1/day (GuardDuty is low; destroy when done)

## What you build

- KMS CMK with key policy (admin + usage roles)
- Encrypted S3 bucket (SSE-KMS), Block Public Access, Bucket Policy deny insecure transport
- CloudTrail → S3 (management events)
- GuardDuty detector enabled
- VPC with restrictive SGs + VPC Flow Logs to S3

## Concepts to verbalize

1. **SG vs NACL** — stateful vs stateless; prefer SG least privilege  
2. **Key policy vs IAM policy** — both must allow for KMS  
3. **Org-level** CloudTrail / GuardDuty delegated admin (theory — needs Organizations)  
4. **Defense in depth** — IAM + network + encryption + detection

## Deploy / Destroy

```bash
cd terraform && terraform init && terraform apply
terraform destroy -auto-approve
```
