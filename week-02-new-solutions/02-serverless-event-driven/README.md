# Lab 02 — Serverless Event-Driven Architecture

**Domain:** 2.1 Design scalable and elastic solutions  
**Time:** 60 min | **Est. cost if destroyed same day:** &lt; $0.50 (Lambda free tier + SQS pennies)

## Theory (10 min)

**Event-driven** systems decouple producers and consumers with durable buffers (SQS) and routing (EventBridge).

| Pattern | AWS building blocks |
|---------|---------------------|
| Sync API | API Gateway → Lambda |
| Async work | Lambda/API → SQS → worker Lambda/ECS |
| Scheduled jobs | EventBridge schedule → targets |
| Failure isolation | DLQ + redrive policies |

**HTTP API** (v2) is cheaper and simpler than REST API unless you need API keys, request validation, or edge caching.

## Architecture

```
 POST /orders                    rate(30 minutes)
      │                                │
      ▼                                ▼
┌─────────────┐                 ┌──────────────┐
│ HTTP API    │───► Lambda ───► │  SQS work    │◀── EventBridge rule
└─────────────┘     (enqueue)   └──────┬───────┘
                                       │ maxReceiveCount=3
                                       ▼
                                 ┌─────────────┐
                                 │  SQS DLQ    │
                                 └─────────────┘
```

## Objectives

1. Wire API Gateway HTTP API to Lambda that enqueues messages
2. Configure SQS redrive to DLQ
3. Send scheduled events from EventBridge to SQS
4. Compare when to use SNS vs SQS vs EventBridge vs Kinesis

## Deploy

```bash
cd terraform
terraform init && terraform apply
```

## Validate

```bash
API="$(terraform output -raw api_endpoint)"
curl -s -X POST "$API/orders" -H 'content-type: application/json' -d '{"sku":"LAB-001"}'

aws sqs receive-message --queue-url "$(terraform output -raw sqs_queue_url)" --max-number-of-messages 1
```

## Destroy

```bash
../../../../shared/scripts/destroy-lab.sh
```

Remove generated `api_lambda.zip` locally if desired (gitignored).

## Exam angles

- **Throttle bursts** → SQS buffer + Lambda concurrency limits / reserved concurrency
- **Exactly-once** → not guaranteed on SQS; design idempotent consumers
- **Fan-out** → SNS to many SQS subscriptions; EventBridge rules with content filtering
- **Ordering** → FIFO SQS + deduplication vs standard queues
- **Poison messages** → DLQ, alarm on DLQ depth, redrive policy