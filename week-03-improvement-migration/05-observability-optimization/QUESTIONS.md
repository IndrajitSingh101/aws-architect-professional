# Lab 05 — Self-check

1. ALB returns 500s but EC2 CPU is low. Where do you look next?

2. Need distributed trace across API Gateway → Lambda → DynamoDB. Service?

3. Logs must be immutable for compliance; 1-year retention. Pattern?

4. Metric spikes only on business hours; static threshold pages at night. Feature?

5. After rightsizing, team wants proof of cost reduction per application. Tool/tag strategy?

<details>
<summary>Answers</summary>

1. **Target group health**, application logs, **5xx at ALB** vs instance, security groups, dependency timeouts (RDS/Dynamo).  
2. **AWS X-Ray** with tracing enabled on API Gateway and Lambda.  
3. **CloudWatch Logs** export to **S3** with Object Lock, or centralized security lake; restrict `logs:DeleteLogGroup`.  
4. **CloudWatch anomaly detection** alarms or composite alarms with business-hours suppression (EventBridge disable).  
5. **Cost allocation tags** + **Cost Explorer** / CUR; activate tags in billing console.
</details>