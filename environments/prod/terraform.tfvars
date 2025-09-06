region        = "us-east-1"
project_name  = "eks-project"
environment   = "prod"
cluster_name  = "eks-prod-cluster"

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets      = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnets       = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
enable_nat_gateway   = true
single_nat_gateway   = false  # For production, use multiple NAT gateways for high availability

# EKS Configuration
cluster_version                  = "1.28"
cluster_endpoint_private_access  = true
cluster_endpoint_public_access   = true

# EKS Managed Node Groups
eks_managed_node_groups = {
  app_nodes = {
    desired_size   = 3
    max_size       = 6
    min_size       = 3
    instance_types = ["m5.large"]
    capacity_type  = "ON_DEMAND"
    disk_size      = 100
    labels = {
      role = "app"
    }
  },
  
  monitoring_nodes = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["m5.large"]
    capacity_type  = "ON_DEMAND"
    disk_size      = 100
    labels = {
      role = "monitoring"
    }
    taints = [
      {
        key    = "dedicated"
        value  = "monitoring"
        effect = "NO_SCHEDULE"
      }
    ]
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
  Environment = "production"
  Terraform   = "true"
  Project     = "eks-project"
  Owner       = "DevOps"
}

tags = {
  BusinessUnit = "Engineering"
  CostCenter   = "10001"
}
