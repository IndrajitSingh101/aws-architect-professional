# AWS Solutions Architect Professional (SAP-C02) — 1-Month Hands-On Prep

Practical, Terraform-first curriculum mapped to the official SAP-C02 domains. Every lab is destroyable so you can practice without leaving paid resources running.

## Exam snapshot

| Domain | Weight | Focus |
|--------|--------|--------|
| **1** Design Solutions for Organizational Complexity | 26% | Networking, security, multi-account, resilience, cost |
| **2** Design for New Solutions | 29% | Deployment, continuity, security, reliability, performance, cost |
| **3** Continuous Improvement for Existing Solutions | 25% | Ops, security, performance, reliability, cost improvements |
| **4** Accelerate Workload Migration & Modernization | 20% | Assess, migrate, re-architect, modernize |

- **Format:** 75 questions (65 scored), ~180 minutes, passing score **750/1000**
- **Style:** Long scenario stems; pick the *best* trade-off (RTO/RPO, cost, ops overhead, security)

## How this repo is organized

```
├── README.md                          ← you are here
├── theory/                            ← concept notes per domain
├── shared/                            ← Terraform providers, scripts, cost guardrails
├── week-01-organizational-complexity/ ← Domain 1 labs
├── week-02-new-solutions/             ← Domain 2 labs
├── week-03-improvement-migration/     ← Domains 3 + 4 labs
├── week-04-capstone/                  ← end-to-end scenarios + exam strategy
├── scenarios/                         ← exam-style decision trees
└── checklists/                        ← daily/weekly progress trackers
```

Each lab folder has:

- `README.md` — theory → objectives → architecture → exam angles
- `terraform/` — deployable IaC (cost-safe defaults)
- `QUESTIONS.md` — scenario Q&A to cement decision-making

## Prerequisites

1. AWS account with admin (or broad) IAM permissions
2. [Terraform](https://developer.hashicorp.com/terraform/install) ≥ 1.5
3. [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured
4. Optional: `jq`, `session-manager-plugin`
5. Prior Associate-level knowledge (SAA-C03 or equivalent experience)

```bash
# Quick sanity check
aws sts get-caller-identity
terraform version
```

## Cost discipline (read before any apply)

| Rule | Why |
|------|-----|
| Prefer `t3.micro` / `t4g.nano` | Cheap compute |
| Default **no NAT Gateway** (use VPC endpoints or public subnets for labs) | NAT ≈ $32+/mo each |
| No Multi-AZ RDS unless the lab requires it | Multi-AZ doubles cost |
| Use `destroy.sh` / `make destroy` after every session | Avoid overnight bills |
| Tag everything `Project=sap-c02-lab` | Easy Cost Explorer filter |
| Set a **$20–50 AWS Budget alert** day 1 | Safety net |

```bash
# From any lab terraform/ directory after you're done:
../../shared/scripts/destroy-lab.sh
# or:
terraform destroy -auto-approve
```

Estimated lab spend if you destroy same-day: **~$5–25 for the full month**. Leaving NAT/RDS/ALB overnight is what burns money.

---

## 1-month schedule

Assume **2–3 hours/day weekdays**, **4–6 hours weekend days**. Adjust intensity to your baseline.

### Week 1 — Organizational Complexity (Domain 1)

| Day | Topic | Lab |
|-----|-------|-----|
| Mon | Multi-VPC networking (TGW, peering, routing) | `week-01/.../01-multi-vpc-networking` |
| Tue | Hybrid DNS, VPN patterns, PrivateLink | `week-01/.../02-hybrid-connectivity` |
| Wed | Security controls (KMS, SG/NACL, GuardDuty, CloudTrail) | `week-01/.../03-security-controls` |
| Thu | Multi-account (Organizations, SCPs, RAM) — theory-heavy | `week-01/.../04-multi-account-org` |
| Fri | Cost visibility (Budgets, tags, Compute Optimizer concepts) | `week-01/.../05-cost-visibility` |
| Sat | Review Domain 1 theory + practice questions | `theory/domain-01.md` |
| Sun | Scenario drill: “connect 50 accounts + on-prem” | `scenarios/domain-01-scenarios.md` |

### Week 2 — Design for New Solutions (Domain 2)

| Day | Topic | Lab |
|-----|-------|-----|
| Mon | HA multi-AZ web app (ALB, ASG, S3, CloudFront) | `week-02/.../01-ha-web-app` |
| Tue | Serverless event-driven (API GW, Lambda, SQS, EventBridge) | `week-02/.../02-serverless-event-driven` |
| Wed | Containers (ECS Fargate + optional EKS concepts) | `week-02/.../03-containers-ecs-eks` |
| Thu | CI/CD & deployment strategies (CodePipeline blue/green) | `week-02/.../04-ci-cd-deployment` |
| Fri | Storage patterns (S3 tiers, EFS, EBS, lifecycle) | `week-02/.../05-data-storage-patterns` |
| Sat | Reliability + performance theory deep dive | `theory/domain-02.md` |
| Sun | Scenario drill: “design greenfield SaaS” | `scenarios/domain-02-scenarios.md` |

### Week 3 — Improvement + Migration (Domains 3 & 4)

| Day | Topic | Lab |
|-----|-------|-----|
| Mon | Multi-Region DR (backup/restore → pilot light → warm standby) | `week-03/.../01-multi-region-dr` |
| Tue | Database strategies (RDS, Aurora, DynamoDB, DMS concepts) | `week-03/.../02-database-strategies` |
| Wed | Migration patterns (7 Rs, MGN, DMS, Snow family) | `week-03/.../03-migration-patterns` |
| Thu | Modernization (containers, Lambda, Step Functions) | `week-03/.../04-modernization` |
| Fri | Observability & continuous optimization | `week-03/.../05-observability-optimization` |
| Sat | Domain 3+4 theory + trade-off matrices | `theory/domain-03.md`, `theory/domain-04.md` |
| Sun | Scenario drill: “migrate + modernize legacy ERP” | `scenarios/domain-03-04-scenarios.md` |

### Week 4 — Capstone + Exam Readiness

| Day | Focus |
|-----|-------|
| Mon–Tue | Capstone: enterprise landing-zone style architecture | `week-04-capstone/01-enterprise-landing-zone` |
| Wed | Timed scenario workshops (exam pacing) | `week-04-capstone/02-scenario-workshops` |
| Thu | Weak-area remediation from checklist gaps | `checklists/` |
| Fri | Full practice exam (official / Tutorials Dojo / Whizlabs) |
| Sat | Review wrong answers → map to Well-Architected pillars |
| Sun | Light review + rest; exam strategy notes | `week-04-capstone/exam-strategy` |

---

## Getting started (first session)

```bash
# 1. Configure shared defaults
cd shared/terraform
cp terraform.tfvars.example terraform.tfvars
# edit region / name_prefix / allowed_cidr

# 2. Create cost budget + tagging baseline (optional but recommended)
cd ../scripts
./setup-budget-alert.sh   # prompts for email

# 3. Run Week 1 Lab 01
cd ../../week-01-organizational-complexity/01-multi-vpc-networking/terraform
terraform init
terraform plan
terraform apply
# ... study, break things, fix ...
../../../../shared/scripts/destroy-lab.sh
```

## Study method that works for SAP

1. **Read theory** for the day's topic (20–30 min)
2. **Deploy the lab** and walk the architecture (45–90 min)
3. **Answer QUESTIONS.md** without looking up first (20 min)
4. **Destroy** infrastructure (5 min)
5. **Map decisions to exam trade-offs**: cost vs reliability vs ops vs security

Exam questions rarely ask “which button to click.” They ask: *given constraints X, which architecture best satisfies Y?*

## Recommended external resources

| Resource | Use for |
|----------|---------|
| [Official SAP-C02 exam guide](https://d1.awsstatic.com/training-and-certification/docs-sa-pro/AWS-Certified-Solutions-Architect-Professional_Exam-Guide_C02.pdf) | Scope of truth |
| AWS Well-Architected Framework | Decision language on the exam |
| AWS Skill Builder – Exam Prep: SAP | Free official path |
| Tutorials Dojo / Whizlabs practice exams | Week 4 pacing |
| AWS Architecture Blog + re:Invent talks | Edge-case patterns |

## Progress tracking

Use `checklists/weekly-progress.md` — check off labs and mark confidence (1–5) per topic. Week 4 remediation is driven by anything ≤ 3.
