#!/usr/bin/env bash
# Create a simple monthly AWS Budget with email alert.
# Requires: aws cli, SNS email confirmation after creation.

set -euo pipefail

BUDGET_NAME="${BUDGET_NAME:-sap-c02-lab-monthly}"
LIMIT="${BUDGET_LIMIT:-30}"
REGION="${AWS_REGION:-us-east-1}"

read -r -p "Email for budget alerts: " EMAIL
if [[ -z "$EMAIL" ]]; then
  echo "Email required."
  exit 1
fi

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

TOPIC_ARN="$(aws sns create-topic --name "${BUDGET_NAME}-alerts" --region "$REGION" --query TopicArn --output text)"
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol email --notification-endpoint "$EMAIL" --region "$REGION" >/dev/null
echo "Confirm the SNS subscription email before alerts work."

TMP="$(mktemp)"
cat > "$TMP" <<EOF
{
  "BudgetName": "${BUDGET_NAME}",
  "BudgetLimit": {
    "Amount": "${LIMIT}",
    "Unit": "USD"
  },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST",
  "CostFilters": {},
  "CostTypes": {
    "IncludeTax": true,
    "IncludeSubscription": true,
    "UseBlended": false,
    "IncludeRefund": false,
    "IncludeCredit": false,
    "IncludeUpfront": true,
    "IncludeRecurring": true,
    "IncludeOtherSubscription": true,
    "IncludeSupport": true,
    "IncludeDiscount": true,
    "UseAmortized": false
  }
}
EOF

NOTIFY="$(mktemp)"
cat > "$NOTIFY" <<EOF
[
  {
    "Notification": {
      "ComparisonOperator": "GREATER_THAN",
      "NotificationType": "ACTUAL",
      "Threshold": 80,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "SNS",
        "Address": "${TOPIC_ARN}"
      }
    ]
  },
  {
    "Notification": {
      "ComparisonOperator": "GREATER_THAN",
      "NotificationType": "FORECASTED",
      "Threshold": 100,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "SNS",
        "Address": "${TOPIC_ARN}"
      }
    ]
  }
]
EOF

aws budgets create-budget \
  --account-id "$ACCOUNT_ID" \
  --budget "file://${TMP}" \
  --notifications-with-subscribers "file://${NOTIFY}" \
  || echo "Budget may already exist — check Billing → Budgets."

rm -f "$TMP" "$NOTIFY"
echo "Budget '${BUDGET_NAME}' set to \$${LIMIT}/month for account ${ACCOUNT_ID}."
