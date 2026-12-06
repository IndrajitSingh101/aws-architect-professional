# Lab 04 — Self-check

1. Why shouldn't workloads run in the management account?

2. Finance wants each business unit's AWS spend visible. Which controls?

3. Network team owns TGW; app accounts need attachment. How without sharing full admin?

4. Developer in Sandbox tries `ec2:RunInstances` in `eu-central-1` but SCP denies. Can an admin IAM policy override the SCP?

<details>
<summary>Answers</summary>

1. Blast radius / blast of credentials: management has org-wide power (billing, SCPs). Compromise is catastrophic.  
2. Linked account billing + cost allocation tags + Cost Categories + Budgets per account/OU.  
3. **AWS RAM** share the TGW (or share subnets from network account). App accounts create attachments with limited IAM.  
4. **No.** SCP is a guardrail ceiling; identity policies cannot grant what SCP denies.
</details>
