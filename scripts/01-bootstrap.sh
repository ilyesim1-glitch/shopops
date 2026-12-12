#!/usr/bin/env bash
# STEP 1 - Initialization & FinOps (run in AWS CloudShell or a terminal with Learner Lab credentials)
set -euo pipefail
REGION=us-east-1
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="shopops-tfstate-${ACCOUNT}"

echo "== Verify LabRole =="
aws iam get-role --role-name LabRole --query 'Role.Arn' --output text

echo "== EKS roles available in this lab (must match terraform variables) =="
aws iam list-roles --query "Roles[?contains(RoleName,'Eks')].RoleName" --output text

echo "== Terraform state bucket + lock table =="
aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null || aws s3api create-bucket --bucket "$BUCKET" --region $REGION
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
aws dynamodb describe-table --table-name shopops-tf-lock >/dev/null 2>&1 || \
  aws dynamodb create-table --table-name shopops-tf-lock \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST --region $REGION

echo "== Billing alert (may be denied in Learner Lab: then just screenshot the denial and track Budget in the lab banner) =="
aws budgets create-budget --account-id "$ACCOUNT" \
  --budget '{"BudgetName":"shopops-10usd","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' || true

sed "s/<ACCOUNT_ID>/${ACCOUNT}/" terraform/backend.hcl.example > terraform/backend.hcl
echo "Done. Backend config written to terraform/backend.hcl"
