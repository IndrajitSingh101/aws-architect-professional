# Lab 04 — Multi-Account Strategy (Organizations / Control Tower)

**Domain:** 1.4 Design a multi-account AWS environment  
**Time:** 90 min (mostly design + optional org APIs)  
**Cost:** Free if you only design; Organizations itself is free

> **Caution:** AWS Organizations and Control Tower changes are sticky. This lab is **primarily a design workshop** with optional read-only / sandbox steps. Do **not** enable Control Tower on a production account for study.

## Learning goals

Design a landing zone that an SAP exam scenario would reward:

```
Management Account (billing, org, SCPs only — no workloads)
└── Security OU
    ├── Log Archive
    └── Audit / Security Tooling
└── Infrastructure OU
    ├── Network (TGW owner)
    └── Shared Services
└── Workloads OU
    ├── Prod
    └── NonProd
└── Sandbox OU
└── Suspended OU
```

## Exercises (no Terraform required for core learning)

### A. Account vending decision matrix

For each workload below, pick OU + account strategy:

| Workload | OU | Dedicated account? | Why |
|----------|----|--------------------|-----|
| PCI payment API | | | |
| Dev experimentation | | | |
| Central Ingress TGW | | | |
| Security Hub + GuardDuty admin | | | |
| CI/CD tooling | | | |

### B. SCP starter set (write JSON)

Draft SCPs for:

1. Deny leave organization  
2. Deny disable CloudTrail / GuardDuty  
3. Deny regions outside `us-east-1` and `us-west-2`  
4. Deny creation of IAM users (force Identity Center / roles)

Templates live in `policies/`.

### C. Cross-account access patterns

Sketch which pattern fits:

- Resource-based policy (S3, KMS, ECR)
- IAM role assumption (`sts:AssumeRole`)
- AWS RAM (TGW, subnets, Resolver rules)
- Service-linked / delegated administrator

### D. Optional Terraform (same-account simulation)

`terraform/` creates **IAM roles simulating** LogArchive / Audit / Network personas and an SCP-shaped IAM permission boundary demo — safe in a single account.

## Exam angles

- Workloads never in management account  
- Central logging account immutable (Object Lock / SCP)  
- RAM for network sharing; not for arbitrary IAM  
- Control Tower Account Factory for vending  
- EventBridge multi-account to security tooling account
