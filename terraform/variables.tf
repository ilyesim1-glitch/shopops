variable "region" {
  type    = string
  default = "us-east-1"
}

variable "cluster_name" {
  type    = string
  default = "eks-shopops"
}

# The brief says 1.30, but 1.30 is out of support by now. Check what EKS offers:
#   aws eks describe-cluster-versions --query "clusterVersions[?status=='STANDARD_SUPPORT'].clusterVersion"
variable "cluster_version" {
  type    = string
  default = "1.34"
}

# Your public IP in CIDR form (curl ifconfig.me), e.g. "41.200.10.5/32"
variable "my_ip_cidr" {
  type = string
}

# Learner Lab: EKS must use its own pre-created roles, not LabRole.
# Verify the exact names first:  aws iam list-roles --query "Roles[?contains(RoleName,'Eks')].RoleName"
variable "eks_cluster_role_name" {
  type    = string
  default = "LabEksClusterRole"
}

variable "eks_node_role_name" {
  type    = string
  default = "LabEksNodeRole"
}

variable "lab_instance_profile" {
  type    = string
  default = "LabInstanceProfile"
}

variable "services" {
  type    = list(string)
  default = ["ui", "catalog", "cart", "orders", "checkout"]
}
