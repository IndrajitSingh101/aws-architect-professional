# Capstone 01 — Enterprise Landing Zone (Design Lab)

**Time:** 3–4 hours | **Deploy:** architecture-first (optional light Terraform in `terraform/`)

This capstone ties Week 1–3 labs into a **multi-account, secure, highly available** platform suitable for a SAP-C02 “design from scratch” prompt.

## Business scenario

**Contoso Digital** is launching a regulated SaaS product (PCI scope for payments API, GDPR for EU users). Requirements:

- AWS Organization with **OU separation**: Security, Infrastructure, Workloads (Prod / NonProd)
- **Shared services** VPC (egress, DNS, logging) + **spoke** VPCs per environment
- **Hub connectivity** via **Transit Gateway** (Week 1 Lab 01)
- **Internet-facing** HA API (Week 2 Lab 01 / 03)
- **Event-driven** order processing (Week 2 Lab 02)
- **DR**: pilot light in second region for data + DNS failover (Week 3 Lab 01)
- **Observability** and cost guardrails (Week 1 Lab 05, Week 3 Lab 05)

## Reference architecture

```mermaid
flowchart TB
  subgraph Org["AWS Organization"]
    subgraph SecOU["Security OU"]
      CT[CloudTrail Org Trail]
      GD[GuardDuty Delegated Admin]
      KMS[KMS CMKs]
    end
    subgraph InfraOU["Infrastructure OU"]
      TGW[Transit Gateway]
      NetVPC[Shared Network VPC]
    end
    subgraph ProdOU["Workloads / Prod"]
      SpokeP[Spoke VPC Prod]
      ALB[ALB + ECS/ASG]
      DDB[(DynamoDB / Aurora)]
    end
    subgraph DR["Region B — Pilot Light"]
      S3R[S3 CRR Replica]
      AMIC[Golden AMIs / ECR]
    end
  end

  Users((Users)) --> CF[CloudFront + WAF]
  CF --> ALB
  SpokeP --> TGW
  NetVPC --> TGW
  SpokeP --> DDB
  DDB -.->|async repl| S3R
```

## Architecture checklist

Use this on exam day for “design a landing zone” stems:

| Area | Decision | Rationale |
|------|----------|-----------|
| Accounts | Multi-account + SCPs | Blast radius, billing, guardrails |
| Network | TGW hub, segmented RTs | Transitive routing, environment isolation |
| Ingress | ALB + WAF + Shield Advanced? | L7 protection; DDoS for critical SaaS |
| Egress | Centralized NAT or VPC endpoints | Inspection, stable egress IPs |
| Identity | IAM Identity Center | Human access; no long-lived IAM users |
| Secrets | Secrets Manager + KMS | Rotation, audit |
| Data | Encrypt at rest (KMS), TLS in transit | Compliance |
| DR | Define RTO/RPO per tier | Pilot light vs warm standby |
| Logging | Org CloudTrail, centralized S3 | Forensics |
| Cost | Tags, Budgets, SCP deny expensive SKUs | Study Lab 05 cost visibility |

## Compose from prior labs (optional build order)

1. **Networking:** `week-01/.../01-multi-vpc-networking` — adapt route tables for prod/nonprod/shared
2. **Hybrid / private access:** `week-01/.../02-hybrid-connectivity` — if on-prem or partner integration in story
3. **Security baseline:** `week-01/.../03-security-controls`
4. **SCP patterns:** `week-01/.../04-multi-account-org` policies (theory)
5. **Public HA API:** `week-02/.../01-ha-web-app` or `03-containers-ecs-eks`
6. **Async domain events:** `week-02/.../02-serverless-event-driven`
7. **CRR / DR data:** `week-03/.../01-multi-region-dr`
8. **Dashboards / alarms:** `week-03/.../05-observability-optimization`

Do **not** leave all stacks running simultaneously — compose on paper first, deploy one slice at a time.

## Optional Terraform (`terraform/`)

Lightweight **tagging-only** placeholder (no org-wide resources that require management account):

```bash
cd terraform
terraform init && terraform apply
terraform destroy -auto-approve
```

Creates an S3 **architecture artifacts** bucket for your diagrams/runbooks (`Lab=capstone-landing-zone`).

## Deliverables (self-graded)

1. One-page **RTO/RPO table** for: static assets, API tier, OLTP DB, audit logs
2. **SCP list** (minimum 3 denies + 1 guardrail for regions)
3. **Network diagram** with CIDRs and TGW route table names
4. **Exam narrative**: 8–10 sentences defending your trade-offs (cost vs security vs ops)

## Exam angles

- Landing zone ≠ single VPC — think **Organization + IAM Identity Center + shared services**
- **PCI** → segmentation, logging, no card data in logs, dedicated CDE account/VPC
- **GDPR** → data residency region choice, encryption, deletion workflows
- **Operational ownership** → who runs the TGW (Infrastructure OU) vs app teams (Workloads OU)