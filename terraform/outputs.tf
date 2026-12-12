output "account_id"      { value = local.account_id }
output "cluster_name"    { value = aws_eks_cluster.shopops.name }
output "ecr_urls"        { value = { for k, r in aws_ecr_repository.svc : k => r.repository_url } }
output "carts_table"     { value = aws_dynamodb_table.carts.name }
output "jenkins_url"     { value = "http://${aws_instance.jenkins.public_ip}:8080" }
output "sns_topic_arn"   { value = aws_sns_topic.alerts.arn }
output "incidents_bucket" { value = aws_s3_bucket.incidents.bucket }
