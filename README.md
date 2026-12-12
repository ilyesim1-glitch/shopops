# ShopOps - Retail store on Amazon EKS (AWS Academy Learner Lab)

Authors: Imami Ilyes Abderraouf & Amine Boutellaa - Supervisor: Prof. Meriem Belguidoum
University of Constantine 2 - NTIC Faculty - DevOps & AWS Cloud

Fork of https://github.com/aws-containers/retail-store-sample-app. Copy this kit to the root of the fork.

| Step | Command |
|------|---------|
| 1 Init & FinOps | `scripts/01-bootstrap.sh` |
| 2 Terraform | `scripts/02-terraform-apply.sh` |
| 3 Retail store + DynamoDB | `scripts/03-deploy-retail.sh` |
| 4 Jenkins | open `jenkins_url` output, unlock with `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`, create a Pipeline job "Pipeline script from SCM" on your fork, add the GitHub webhook `http://<ip>:8080/github-webhook/` |
| 5 Monitoring | `scripts/05-monitoring.sh` |
| 6 CloudWatch -> SNS -> Lambda | `scripts/06-test-cloudwatch.sh` |
| 7 HPA / rollback / cleanup | `scripts/07-hpa-loadtest.sh`, then `scripts/cleanup.sh` |

Learner Lab rules applied: EKS uses the pre-created LabEks* roles (check names with `aws iam list-roles`, override with `-var eks_cluster_role_name=... -var eks_node_role_name=...`); Lambda uses LabRole; LabRole is read-only on ECR, so Jenkins pushes with your session credentials stored as 3 Jenkins secrets (`aws-access-key-id`, `aws-secret-access-key`, `aws-session-token`), refreshed each session. No AWS key in Git. Never commit `terraform/backend.hcl`, `*.tfstate`, `tfplan`.
Learner Lab: a new session gets new temporary credentials; re-run `aws eks update-kubeconfig`.
