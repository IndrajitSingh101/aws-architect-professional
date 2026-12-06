# SAP-C02 Exam Strategy

**Format:** ~75 questions, **180 minutes**, pass **750/1000** (65 scored + 10 unscored pilots).

SAP is a **judgment exam**: long scenarios, multiple valid-sounding options. Your job is the **best trade-off** given explicit constraints.

## Pacing

| Phase | Time | Action |
|-------|------|--------|
| First pass | 120 min | ~1.6 min/question — answer easy/medium, flag hard |
| Second pass | 45 min | Re-read flagged stems; eliminate two options |
| Buffer | 15 min | Sanity check multi-select counts; guess nothing blank |

- On flagged questions, note **constraint keywords**: RTO, RPO, HIPAA, “least operational overhead,” “most cost-effective,” “immutable.”
- Multi-select: confirm whether stem says **Choose 2** or **Choose 3** — wrong count = wrong.

## Elimination tactics

1. **Violates constraint** — eliminate first (wrong region, breaks compliance, increases RTO beyond requirement).  
2. **Over-engineering** — EKS + custom everything when team is tiny → likely wrong unless stem demands Kubernetes.  
3. **Under-engineering** — single-AZ production DB when HA required.  
4. **Wrong tool class** — DMS vs MGN vs DataSync vs Snow family.  
5. **Ops burden** — “manual nightly scripts” loses to managed when cost is comparable.

## Keyword → service quick map

| Stem signal | Lean toward |
|-------------|-------------|
| Spiky, event-driven | Lambda, SQS, EventBridge |
| Steady HTTP, containers | ECS Fargate, ALB |
| Kubernetes required | EKS |
| 7 Rs / portfolio | Migration Hub, MGN, DMS |
| Org-wide deny | SCP |
| Cross-account access | IAM roles + trust, RAM |
| Transitive routing | Transit Gateway |
| Private SaaS consumption | PrivateLink / VPC Lattice |
| Object archive | S3 Glacier / Intelligent-Tiering |
| SQL HA, sub-ms failover | Aurora Global |
| Unpredictable NoSQL scale | DynamoDB on-demand |

## Well-Architected Framework as answer language

When two options technically work, prefer the one that explicitly improves:

- **Security** — encryption, least privilege, logging  
- **Reliability** — multi-AZ/region, backoff, health checks  
- **Performance** — caching, right sizing, async  
- **Cost** — right tier, commitments after stable usage  
- **Operational excellence** — managed, IaC, observability  
- **Sustainability** — Graviton, fewer resources (tie-breaker)

## Last-week plan

| Day | Focus |
|-----|-------|
| D-7 | Full timed practice exam; log weak domains |
| D-6 | Remediate domains ≤3 on `checklists/weekly-progress.md` |
| D-5 | Scenario files + capstone workshops (no new services) |
| D-4 | Second practice exam (different vendor if possible) |
| D-3 | Review **wrong answers only**; 1-page cheat sheet |
| D-2 | Light: `theory/domain-*.md` skim + REST |
| D-1 | IDs, hydration, sleep — no all-nighter |

## Day-of checklist

- [ ] Government ID matches registration  
- [ ] Quiet space, power, wired network if possible  
- [ ] Whiteboard/dry-erase allowed per Pearson rules — use for diagrams  
- [ ] Read full multi-select before submitting  
- [ ] Mark questions where you chose “least bad” — revisit if time  

## Mindset

You are the **accountable architect**, not the operator clicking every feature. Recommend designs you could defend to security, finance, and an on-call engineer in the same meeting.