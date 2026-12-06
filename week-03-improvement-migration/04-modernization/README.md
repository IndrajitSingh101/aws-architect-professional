# Lab 04 — Modernization (Strangler Fig Pattern)

**Domain:** 4.3 Modernize architectures  
**Time:** 75 min | **Est. cost:** &lt; $0.50

## Theory (15 min)

The **Strangler Fig** pattern incrementally replaces a legacy system:

1. Place a **facade** (API Gateway, ALB path rules) in front of the monolith
2. Route **new features** to modern services (Lambda, containers)
3. Gradually **migrate endpoints** until the legacy system can be retired

This lab wires **API Gateway (REST)** → **Step Functions (sync)** → **Lambda** standing in for a legacy component.

```
 Client
   │
   ▼
 API Gateway POST /orders
   │
   ▼
 Step Functions (orchestration)
   │
   ▼
 Lambda "legacy-stub"  ───► (eventually replace with new microservices)
```

## Objectives

1. Explain strangler vs big-bang rewrite risks
2. Use Step Functions for workflow orchestration during migration
3. Describe how ALB path-based routing achieves the same at the edge
4. Map modernization to **Refactor** in the 7 Rs

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Validate

```bash
curl -s -X POST "$(terraform output -raw api_invoke_url)" -H 'content-type: application/json' -d '{"orderId":"42"}'
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

## Exam angles

- **Reduce migration risk** → strangler + feature flags
- **Long-running workflows with human approval** → Step Functions Standard
- **High-volume short workflows** → Step Functions Express or Lambda directly
- **Event-driven decoupling** → EventBridge between new services while legacy remains