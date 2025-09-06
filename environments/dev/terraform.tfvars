region        = "us-east-1"
project_name  = "eks-project"
environment   = "dev"
cluster_name  = "eks-dev-cluster"

# VPC Configuration
vpc_cidr             = "10.1.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]
private_subnets      = ["10.1.1.0/24", "10.1.2.0/24"]
public_subnets       = ["10.1.101.0/24", "10.1.102.0/24"]
enable_nat_gateway   = true
single_nat_gateway   = true  # For dev, a single NAT gateway is sufficient

# EKS Configuration
cluster_version                  = "1.28"
cluster_endpoint_private_access  = true
cluster_endpoint_public_access   = true

# EKS Managed Node Groups
eks_managed_node_groups = {
  default_node_group = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["t3.medium"]
    capacity_type  = "SPOT"  # Use SPOT instances for dev to save costs
    disk_size      = 50
    labels = {
      role = "default"
    }
  }
}

# AWS Auth Configuration
aws_auth_roles = [
  {
    rolearn  = "arn:aws:iam::ACCOUNT_ID:role/Admin"  # Replace with your actual admin role ARN
    username = "admin"
    groups   = ["system:masters"]
  }
]

aws_auth_users = [
  {
    userarn  = "arn:aws:iam::ACCOUNT_ID:user/admin"  # Replace with your actual admin user ARN
    username = "admin"
    groups   = ["system:masters"]
  }
]

# Tags
default_tags = {
  Environment = "development"
  Terraform   = "true"
  Project     = "eks-project"
  Owner       = "DevOps"
}

tags = {
  BusinessUnit = "Engineering"
  CostCenter   = "10002"
}
