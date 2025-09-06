# EKS Terraform Deployment Guide

This document outlines the values that need to be replaced or updated before applying the Terraform configuration. Follow these steps to ensure a successful deployment.

## Pre-Deployment Checklist

### 1. S3 Backend Configuration

Before initializing Terraform, you need to create an S3 bucket and DynamoDB table for remote state management:

```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://eks-terraform-state-bucket --region us-east-1

# Enable versioning on the bucket
aws s3api put-bucket-versioning --bucket eks-terraform-state-bucket --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

Then update the backend configuration files if needed:

- `/home/shyam/aws-terraform-eks/environments/prod/backend.tfvars`
- `/home/shyam/aws-terraform-eks/environments/stage/backend.tfvars`
- `/home/shyam/aws-terraform-eks/environments/dev/backend.tfvars`

Replace:
- `bucket` value with your actual S3 bucket name
- `region` with your preferred AWS region

### 2. AWS Account Information

Update the following files with your AWS account information:

#### Production Environment (`/home/shyam/aws-terraform-eks/environments/prod/terraform.tfvars`):

1. Replace `ACCOUNT_ID` in the `aws_auth_roles` and `aws_auth_users` sections with your actual AWS account ID:

```hcl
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
```

2. Review and update the AWS region if needed:
```hcl
region = "us-east-1"
```

#### Development Environment (`/home/shyam/aws-terraform-eks/environments/dev/terraform.tfvars`):

1. Replace `ACCOUNT_ID` in the `aws_auth_roles` and `aws_auth_users` sections with your actual AWS account ID (same as above).

2. Review and update the AWS region if needed.

#### Staging Environment (`/home/shyam/aws-terraform-eks/environments/stage/terraform.tfvars`):

1. Replace `ACCOUNT_ID` in the `aws_auth_roles` and `aws_auth_users` sections with your actual AWS account ID (same as above).

2. Review and update the AWS region if needed.

### 3. Network Configuration

Review and update the network configuration based on your requirements:

#### Production Environment:
```hcl
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets      = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnets       = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
```

#### Development Environment:
```hcl
vpc_cidr             = "10.1.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]
private_subnets      = ["10.1.1.0/24", "10.1.2.0/24"]
public_subnets       = ["10.1.101.0/24", "10.1.102.0/24"]
```

#### Staging Environment:
```hcl
vpc_cidr             = "10.2.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets      = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
public_subnets       = ["10.2.101.0/24", "10.2.102.0/24", "10.2.103.0/24"]
```

Ensure these CIDR ranges don't conflict with existing VPCs in your AWS account.

### 4. EKS Cluster Configuration

Review and update the EKS cluster configuration:

#### Production Environment:
```hcl
cluster_name  = "eks-prod-cluster"
cluster_version = "1.28"  # Update to the latest supported version if needed
```

#### Development Environment:
```hcl
cluster_name  = "eks-dev-cluster"
cluster_version = "1.28"  # Update to the latest supported version if needed
```

#### Staging Environment:
```hcl
cluster_name  = "eks-stage-cluster"
cluster_version = "1.28"  # Update to the latest supported version if needed
```

### 5. Node Group Configuration

Review and update the node group configuration based on your workload requirements:

#### Production Environment:
```hcl
eks_managed_node_groups = {
  app_nodes = {
    desired_size   = 3
    max_size       = 6
    min_size       = 3
    instance_types = ["m5.large"]  # Update based on your workload requirements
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
    instance_types = ["m5.large"]  # Update based on your workload requirements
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
```

#### Development Environment:
```hcl
eks_managed_node_groups = {
  default_node_group = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["t3.medium"]  # Update based on your workload requirements
    capacity_type  = "SPOT"
    disk_size      = 50
    labels = {
      role = "default"
    }
  }
}
```

#### Staging Environment:
```hcl
eks_managed_node_groups = {
  app_nodes = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["m5.large"]  # Update based on your workload requirements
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
    instance_types = ["m5.large"]  # Update based on your workload requirements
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
```

### 6. Tags Configuration

Review and update the tags based on your organization's tagging strategy:

```hcl
default_tags = {
  Environment = "production"  # or "development" or "staging"
  Terraform   = "true"
  Project     = "eks-project"
  Owner       = "DevOps"  # Update with your team name
}

tags = {
  BusinessUnit = "Engineering"  # Update with your business unit
  CostCenter   = "10001"  # Update with your cost center
}
```

## Deployment Steps

After updating all the necessary values, follow these steps to deploy:

1. Initialize Terraform with the appropriate backend configuration:

```bash
# For production
terraform init -backend-config=environments/prod/backend.tfvars

# For staging
terraform init -backend-config=environments/stage/backend.tfvars

# For development
terraform init -backend-config=environments/dev/backend.tfvars
```

2. Plan the deployment:

```bash
# For production
terraform plan -var-file=environments/prod/terraform.tfvars -out=tfplan

# For staging
terraform plan -var-file=environments/stage/terraform.tfvars -out=tfplan

# For development
terraform plan -var-file=environments/dev/terraform.tfvars -out=tfplan
```

3. Review the plan carefully to ensure it matches your expectations.

4. Apply the configuration:

```bash
terraform apply tfplan
```

5. Configure kubectl to connect to your new cluster:

```bash
# For production
aws eks update-kubeconfig --name eks-prod-cluster --region us-east-1

# For staging
aws eks update-kubeconfig --name eks-stage-cluster --region us-east-1

# For development
aws eks update-kubeconfig --name eks-dev-cluster --region us-east-1
```

## Post-Deployment Verification

After deployment, verify that your cluster is working correctly:

```bash
# Check nodes
kubectl get nodes

# Check pods in kube-system namespace
kubectl get pods -n kube-system

# Check cluster info
kubectl cluster-info
```

## Troubleshooting

If you encounter issues during deployment:

1. Check the Terraform logs for detailed error messages
2. Verify that your AWS credentials have the necessary permissions
3. Ensure that the specified AWS region supports all the services being used
4. Check that the CIDR ranges don't conflict with existing VPCs
5. Verify that the specified instance types are available in the selected availability zones
