# Domain 1 — Design Solutions for Organizational Complexity (26%)

## Mental model

You’re designing for **many accounts, hybrid networks, shared services, and governance** — not a single VPC app. Exam answers favor **centralized control + decentralized execution** (Organizations, Control Tower, TGW, RAM, SCPs).

---

## 1.1 Network connectivity strategies

### Patterns you must know cold

| Pattern | When to use | Exam trap |
|---------|-------------|-----------|
| **VPC Peering** | Few VPCs, no transitive routing needed | Not transitive; no overlapping CIDRs |
| **Transit Gateway (TGW)** | Many VPCs, hub-spoke, shared services, hybrid | Default route tables / segmentation |
| **AWS PrivateLink** | Expose service privately across accounts/VPCs | Consumer creates interface endpoint |
| **VPN (Site-to-Site)** | Quick hybrid; backup to DX | Bandwidth/latency limits |
| **Direct Connect** | Consistent bandwidth, lower latency, compliance | Needs redundancy (DX + VPN) |
| **VPC Lattice** | Service-to-service across VPCs/accounts (app layer) | Complements, doesn’t replace TGW for network |

### Hybrid DNS

- **Route 53 Resolver** inbound/outbound endpoints + forwarding rules
- Split-horizon DNS (private hosted zones + on-prem conditional forwarders)
- Exam: “resolve `corp.local` from VPC and `amazonaws.com` from on-prem” → Resolver + rules

### Segmentation

- Hub VPC for shared services (AD, inspection, egress)
- Separate TGW route tables: prod / nonprod / shared / on-prem
- Inspection VPC with Gateway Load Balancer (firewall appliances)

### Traffic monitoring

- VPC Flow Logs → S3 / CloudWatch / Athena
- Traffic Mirroring for deep packet inspection
- Reachability Analyzer / Network Access Analyzer for troubleshooting

---

## 1.2 Security controls

| Control | Role |
|---------|------|
| **IAM + Identity Center (SSO)** | Workforce identity; permission sets |
| **SCPs** | Guardrails (deny regions, deny leave org, deny disable CloudTrail) |
| **KMS** | CMKs, key policies, cross-account grants |
| **CloudTrail org trail** | Central audit in log archive account |
| **GuardDuty / Security Hub / Macie / Inspector** | Detection & findings aggregation |
| **AWS Config + Conformance Packs** | Drift / compliance |
| **SG vs NACL** | Stateful vs stateless; exam loves least-privilege SGs |

Encryption at rest + in transit is table stakes. Prefer **AWS-managed services with encryption defaults** unless customer-managed keys are required for compliance.

---

## 1.3 Reliable & resilient architectures

Know **RTO/RPO → DR strategy** mapping:

| Strategy | RTO | RPO | Cost |
|----------|-----|-----|------|
| Backup & restore | Hours | Hours | $ |
| Pilot light | Tens of min | Minutes | $$ |
| Warm standby | Minutes | Seconds–min | $$$ |
| Multi-site active/active | Near-zero | Near-zero | $$$$ |

Also: multi-AZ for HA *within* region; multi-Region for DR. Don’t confuse them on the exam.

---

## 1.4 Multi-account environment

**Recommended structure (Landing Zone / Control Tower):**

- Management account (billing, org, SCPs only)
- Security / Log Archive / Audit
- Shared Services / Network
- Workload OUs: Prod / NonProd / Sandbox
- Suspended / Quarantine OU

**Resource Access Manager (RAM):** share TGW, subnets, Route 53 rules, License Manager configs.

**EventBridge** for multi-account event routing to security account.

---

## 1.5 Cost optimization & visibility

- **Budgets + Cost Anomaly Detection**
- Tagging taxonomy: `CostCenter`, `Environment`, `Application`, `Owner`
- **Compute Optimizer**, **S3 Storage Lens**, **Trusted Advisor**
- Purchase options: On-Demand vs Savings Plans vs Reserved vs Spot
- Exam: “reduce cost without changing architecture much” → rightsizing, SP/RI, S3 Intelligent-Tiering, Aurora Serverless v2 where fit

---

## Decision cheatsheet

1. Many VPCs + hybrid → **TGW**, not mesh peering  
2. Expose SaaS privately → **PrivateLink**  
3. Prevent root / Region misuse → **SCPs**  
4. Share network hub → **RAM + TGW**  
5. Central logs → **org CloudTrail → S3 (log archive) + GuardDuty admin**
