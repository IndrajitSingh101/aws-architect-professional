# Lab 04 — Self-check

1. Monolith still owns checkout; new recommendation service is Lambda. Routing layer at the edge?

2. Step Functions Standard vs Express — when is Express appropriate?

3. Legacy API must stay on same hostname/path during migration. Two AWS mechanisms?

4. Team wants saga pattern for distributed transactions across new microservices. Service?

5. Big-bang cutover weekend failed; rolls back poorly. What pattern should have been used instead?

<details>
<summary>Answers</summary>

1. **API Gateway** custom domain + routing, or **ALB listener rules** / **CloudFront behaviors** to split traffic by path.  
2. **Express** — high volume, short duration (&lt; 5 min), idempotent, no long human tasks; **Standard** for auditable long workflows.  
3. **ALB path-based routing** or **API Gateway** stage/canary deployments; Route 53 weighted records for gradual shift.  
4. **Step Functions** (with compensation states) — not 2PC across RDS; design sagas explicitly.  
5. **Strangler fig** with phased routing and parallel run / DMS CDC validation.
</details>