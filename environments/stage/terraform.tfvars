region        = "us-east-1"
project_name  = "eks-project"
environment   = "stage"
cluster_name  = "eks-stage-cluster"

# VPC Configuration
vpc_cidr             = "10.2.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets      = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
public_subnets       = ["10.2.101.0/24", "10.2.102.0/24", "10.2.103.0/24"]
enable_nat_gateway   = true
single_nat_gateway   = true  # For staging, a single NAT gateway is sufficient

# EKS Configuration
cluster_version                  = "1.28"
cluster_endpoint_private_access  = true
cluster_endpoint_public_access   = true

# EKS Managed Node Groups
eks_managed_node_groups = {
  app_nodes = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["m5.large"]
    capacity_type  = "ON_DEMAND"
    disk_size      = 100
    labels = {
      role = "app"
    }
  },
  
  monitoring_nodes = {
    desired_size   = 1
    max_size       = 3
    min_size       = 1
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
  Environment = "staging"
  Terraform   = "true"
  Project     = "eks-project"
  Owner       = "DevOps"
}

tags = {
  BusinessUnit = "Engineering"
  CostCenter   = "10003"
}
