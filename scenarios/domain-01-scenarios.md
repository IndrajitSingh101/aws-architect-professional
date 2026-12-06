# Domain 1 — Organizational Complexity Scenarios

## Scenario 1.1 — Spoke isolation

Three LOBs each have a VPC in the same account. Prod in `10.1.0.0/16` must not reach sandbox `10.3.0.0/16`, but all need a shared services VPC `10.0.0.0/16`.

**Best approach?**

A. Full mesh VPC peering  
B. Transit Gateway with separate route tables for prod/shared vs sandbox  
C. Single VPC with subnets only  
D. Public internet between apps  

<details>
<summary>Answer</summary>

**B** — Segmented **TGW route tables** attach prod+shared and sandbox+shared without prod↔sandbox paths.
</details>

## Scenario 1.2 — SaaS from VPC

Finance users in private subnets must reach a third-party API **without** traversing the public internet. Vendor offers private connectivity.

**Best approach?**

A. NAT Gateway + public API endpoint  
B. AWS PrivateLink interface VPC endpoint to vendor service  
C. Open security group 0.0.0.0/0:443  
D. VPN from each user's laptop  

<details>
<summary>Answer</summary>

**B** — **PrivateLink** keeps traffic on AWS network to vendor ENI.
</details>

## Scenario 1.3 — SCP vs IAM

Security wants to ensure **no S3 bucket is public** in member accounts. Developers have admin in dev accounts.

**Where to enforce?**

A. Bucket policies only  
B. IAM user policies in each account  
C. Service Control Policy at OU level denying `s3:PutBucketPublicAccessBlock` bypass patterns / public ACLs  
D. Security group rules  

<details>
<summary>Answer</summary>

**C** — **SCPs** guardrails apply even to admins in member accounts (plus S3 Account Public Access Block).
</details>

## Scenario 1.4 — Hybrid DNS

On-prem resolves `internal.corp`; AWS workloads need `*.aws.corp` and on-prem names bidirectionally.

**Services?**

A. Route 53 Resolver endpoints + conditional forwarding rules  
B. CloudFront  
C. API Gateway  
D. DynamoDB  

<details>
<summary>Answer</summary>

**A** — **Inbound/outbound Resolver endpoints** + rules for hybrid DNS.
</details>

## Scenario 1.5 — Cost allocation

500 accounts, chargeback by `CostCenter` tag required within 24h of resource create.

**Best combo?**

A. Manual spreadsheet  
B. Tag policies / SCP `aws:RequestTag/CostCenter` + Cost Allocation Tags activated  
C. Disable Cost Explorer  
D. One shared payer without tags  

<details>
<summary>Answer</summary>

**B** — **Enforce tags at create** (SCP/tag policies) + activate for billing reports.
</details>

## Scenario 1.6 — Inspection VPC

All egress from spokes must pass through a firewall appliance that maintains flow symmetry.

**TGW setting?**

A. Default route table only  
B. **Appliance Mode** on the inspection VPC attachment  
C. Disable DNS  
D. Internet gateway in every spoke  

<details>
<summary>Answer</summary>

**B** — **Appliance Mode** ensures same AZ inspection for return traffic.
</details>