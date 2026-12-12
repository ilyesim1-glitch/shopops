#!/usr/bin/env bash
# STEP 5 - Prometheus + Grafana with EBS gp3 persistence
set -euo pipefail
cd "$(dirname "$0")/.."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace -f monitoring/values.yaml --wait --timeout 10m
kubectl get pvc -n monitoring
kubectl apply -f monitoring/crashloop-rule.yaml
echo "Grafana : kubectl port-forward svc/monitoring-grafana 3000:80 -n monitoring  (user admin)"
echo "Import dashboard ID 15760 (Kubernetes / Views / Pods) or 315, then Export -> JSON"
echo "Test alert: kubectl run crash --image=busybox -n retail -- /bin/sh -c 'exit 1'"
