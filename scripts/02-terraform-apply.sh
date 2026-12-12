#!/usr/bin/env bash
# STEP 2 - Terraform foundation (VPC, EKS, ECR, DynamoDB, Jenkins, SNS/Lambda/CloudWatch)
set -euo pipefail
cd "$(dirname "$0")/../terraform"
MYIP="$(curl -s https://checkip.amazonaws.com | tr -d '\n')/32"
terraform init -backend-config=backend.hcl
terraform fmt -check
terraform validate
terraform plan -var "my_ip_cidr=${MYIP}" -out tfplan
terraform apply tfplan
terraform output
aws eks update-kubeconfig --name eks-shopops --region us-east-1
kubectl get nodes
