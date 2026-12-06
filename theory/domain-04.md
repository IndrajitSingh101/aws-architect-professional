# Domain 4 — Accelerate Workload Migration & Modernization (20%)

## 7 Rs of migration

| R | Meaning | Typical AWS tools |
|---|---------|-------------------|
| Rehost | Lift-and-shift | MGN (Application Migration Service) |
| Relocate | Hypervisor-level (e.g., VMware → VMC) | VMware Cloud on AWS |
| Replatform | Lift-tinker-shift | RDS instead of self-managed MySQL |
| Refactor / Re-architect | Cloud-native rewrite | Lambda, containers, microservices |
| Repurchase | Move to SaaS | Replace self-hosted with managed SaaS |
| Retire | Turn off | Discovery → decommission |
| Retain | Leave on-prem (for now) | Hybrid connectivity |

## Assessment

- **Migration Hub** / Discovery / Application Discovery Service
- **ADS** agentless vs agent-based
- Dependency mapping before wave planning
- Business case: TCO, licensing (MAP)

## Migration approaches

| Workload | Prefer |
|----------|--------|
| Large VMs / many servers | MGN continuous replication → cutover |
| Databases | DMS (+ SCT for schema conversion) |
| Petabyte archives / remote sites | Snowball Edge / Snowmobile |
| Files | DataSync, Transfer Family |
| Incremental object data | S3 Transfer Acceleration / multipart / CRR |

## Modernization paths

1. Rehost → stabilize → observe  
2. Replatform DB to RDS/Aurora  
3. Containerize (ECS/EKS/App Runner)  
4. Extract services → events (EventBridge/SQS)  
5. Serverless where scale-to-zero wins  

**Strangler fig:** gradually replace monolith endpoints with new services behind API Gateway / ALB.

## Exam cues

- “Minimal code change, tight deadline” → **Rehost (MGN)**  
- “Reduce DB ops burden” → **RDS/Aurora (replatform)**  
- “Need global scale & pay-per-use” → **Refactor to serverless/DynamoDB**  
- “Oracle → PostgreSQL” → **SCT + DMS**  
- “Connected factory with intermittent WAN” → **Snow / DataSync**
