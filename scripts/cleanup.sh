#!/usr/bin/env bash
# FinOps protocol - run before closing every Learner Lab session
set -uo pipefail
cd "$(dirname "$0")/.."
aws eks update-kubeconfig --name eks-shopops --region us-east-1 >/dev/null 2>&1

kubectl delete svc --all -n retail            # releases the load balancer
helm uninstall monitoring -n monitoring
kubectl delete pvc --all -n monitoring        # releases the EBS volumes
sleep 60

( cd terraform && terraform destroy -auto-approve -var "my_ip_cidr=0.0.0.0/32" )

echo "== CLI verification (all lists must be empty) =="
aws eks list-clusters --region us-east-1
aws elb describe-load-balancers --query 'LoadBalancerDescriptions[].DNSName' --region us-east-1
aws elbv2 describe-load-balancers --query 'LoadBalancers[].LoadBalancerArn' --region us-east-1
aws ec2 describe-volumes --filters Name=status,Values=available --query 'Volumes[].VolumeId' --region us-east-1
aws ec2 describe-instances --filters Name=instance-state-name,Values=running --query 'Reservations[].Instances[].InstanceId' --region us-east-1
aws ec2 describe-nat-gateways --filter Name=state,Values=available --query 'NatGateways[].NatGatewayId' --region us-east-1
