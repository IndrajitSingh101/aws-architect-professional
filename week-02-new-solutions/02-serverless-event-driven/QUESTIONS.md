# Lab 02 — Self-check

1. API Gateway returns 503; Lambda logs show no invocations. Likely cause?

2. Consumer Lambda times out on some messages; same messages reappear. After three failures, where do they go?

3. Ten microservices need to react to `order.created` with different filters. SNS topic vs EventBridge bus?

4. Peak 50k messages/second, many consumers need full stream history for replay. SQS or Kinesis?

5. Payment workflow must run steps in order with retries per step. Best orchestration service?

<details>
<summary>Answers</summary>

1. **Integration/permission** issue (Lambda resource policy), wrong stage/route, or **Lambda concurrency** exhausted at account level — check API Gateway execution logs and Lambda permissions first.  
2. **DLQ** via redrive policy (`maxReceiveCount`). Fix consumer timeout/visibility timeout alignment (`visibility_timeout` ≥ Lambda timeout × batches).  
3. **Amazon EventBridge** — content-based filtering, schema registry, multiple rules without coupling publishers to subscriber endpoints. SNS fan-out works but filtering is weaker.  
4. **Kinesis Data Streams** (or MSK) for high throughput + replay; SQS is pull-based and not a long-retention shared log.  
5. **AWS Step Functions** (Standard for orchestration, Express for high volume short flows).
</details>