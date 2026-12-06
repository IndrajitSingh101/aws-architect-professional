# Lab 03 — Self-check

1. EC2 role can decrypt with KMS but still gets AccessDenied. What else to check?

2. How do you prevent any account in the OU from disabling CloudTrail?

3. S3 bucket must be accessible only via CloudFront. Which controls?

4. Difference between GuardDuty and Security Hub?

<details>
<summary>Answers</summary>

1. **KMS key policy** must grant the role `kms:Decrypt` (IAM alone is insufficient if key policy doesn't allow).  
2. **SCP** deny on `cloudtrail:StopLogging` / `DeleteTrail` (and similar).  
3. S3 Block Public Access; bucket policy allow only CloudFront service principal / OAC; deny non-HTTPS.  
4. GuardDuty = threat detection (findings). Security Hub = aggregation / standards / score across services.
</details>
