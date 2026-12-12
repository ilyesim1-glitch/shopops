#!/usr/bin/env bash
# STEP 7 - HPA, load test, rolling update, rollback
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl set resources deployment/ui -n retail --requests=cpu=100m --limits=cpu=500m
kubectl apply -f k8s/hpa-ui.yaml

# Load test from inside the cluster (stop with Ctrl+C, watch in another terminal: kubectl get hpa -n retail -w)
kubectl run loadgen -n retail --rm -it --image=busybox:1.36 --restart=Never -- \
  /bin/sh -c 'while true; do wget -q -O- http://ui/ >/dev/null; done'

# Rolling update + rollback demo (run manually after the load test):
#   kubectl set image deployment/ui ui=public.ecr.aws/aws-containers/retail-store-sample-ui:does-not-exist -n retail
#   kubectl rollout status deployment/ui -n retail --timeout=60s   # fails
#   kubectl rollout undo deployment/ui -n retail
#   kubectl rollout history deployment/ui -n retail
