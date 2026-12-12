#!/usr/bin/env bash
# STEP 3 - Retail store (5 microservices) + DynamoDB cart
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl create namespace retail --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f k8s/storageclass-gp3.yaml

# Unified manifest from the AWS repository (in-cluster MySQL/Redis/etc. = "minimal" mode)
kubectl apply -n retail -f https://github.com/aws-containers/retail-store-sample-app/releases/latest/download/kubernetes.yaml
kubectl wait -n retail --for=condition=available deployment --all --timeout=300s

# Point the cart service to the DynamoDB table created by Terraform
kubectl set env deployment/cart -n retail \
  RETAIL_CART_PERSISTENCE_PROVIDER=dynamodb \
  RETAIL_CART_PERSISTENCE_DYNAMODB_TABLE_NAME=shopops-carts \
  AWS_REGION=us-east-1 AWS_DEFAULT_REGION=us-east-1
kubectl rollout status deployment/cart -n retail --timeout=180s

# Expose the UI through a Classic/Network Load Balancer
kubectl patch svc ui -n retail -p '{"spec":{"type":"LoadBalancer"}}'
echo "Waiting for the load balancer hostname..."
until kubectl get svc ui -n retail -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' | grep -q .; do sleep 10; done
echo "Shop URL: http://$(kubectl get svc ui -n retail -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')"

# Probes check (required deliverable): list what the manifest already defines
kubectl get deploy -n retail -o custom-columns=NAME:.metadata.name,LIVENESS:.spec.template.spec.containers[0].livenessProbe.httpGet.path,READINESS:.spec.template.spec.containers[0].readinessProbe.httpGet.path
