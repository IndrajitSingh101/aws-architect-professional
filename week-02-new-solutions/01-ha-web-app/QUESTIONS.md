# Lab 01 — Self-check

1. Users report 502s only from one Availability Zone. ASG shows healthy in that AZ. First check?

2. Steady HTTP traffic, need lowest latency for global users. What layers do you add on top of this lab’s ALB?

3. App stores uploads on local disk. You scale ASG to 3. What breaks and how do you fix it?

4. RTO must be minutes; you can tolerate brief DNS/cache staleness. Cheapest HA pattern for this web tier?

5. Security team wants no public IPs on app instances. Minimal change to this architecture?

<details>
<summary>Answers</summary>

1. **ALB target group health** in the affected AZ (unhealthy targets behind listener), security groups, subnet routing. ASG “Healthy” alone does not mean ALB marks targets healthy.  
2. **Amazon CloudFront** (edge caching + TLS) optionally with WAF; Route 53 latency routing if multi-region.  
3. **Local disk is not shared** — uploads appear only on one instance. Fix: **S3** (or EFS if POSIX needed) for shared object storage; keep instances stateless.  
4. **Multi-AZ ALB + ASG** (already) with min capacity ≥1 per AZ in production; for RTO “minutes,” ASG replacement + health checks beat manual recovery. Add Route 53 health checks for DNS failover if multi-region.  
5. Move instances to **private subnets**; ALB stays public; outbound via **NAT Gateway** or **VPC endpoints** (SSM for management without SSH). Trade-off: NAT cost vs security.
</details>