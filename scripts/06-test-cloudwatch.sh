#!/usr/bin/env bash
# STEP 6 - Force the alarm without waiting for real CPU load, then verify the chain
set -euo pipefail
aws cloudwatch set-alarm-state --alarm-name shopops-eks-node-cpu-high \
  --state-value ALARM --state-reason "Manual test for the ShopOps demo"
sleep 15
aws dynamodb scan --table-name shopops-incidents --max-items 5
aws s3 ls "s3://shopops-incidents-$(aws sts get-caller-identity --query Account --output text)/incidents/" --recursive
aws logs tail /aws/lambda/shopops-incident-handler --since 5m
