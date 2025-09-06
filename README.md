# AWS EKS Terraform Project

This repository contains Terraform code to deploy a production-ready Amazon EKS (Elastic Kubernetes Service) cluster with proper security measures and best practices.

## Project Structure

```
aws-terraform-eks/
├── modules/
│   ├── vpc/                  # VPC module for network infrastructure
│   ├── eks/                  # EKS module for cluster configuration
│   └── security/             # Security module for security groups and IAM roles
├── environments/
│   ├── dev/                  # Development environment configuration
│   ├── stage/                # Staging environment configuration
│   └── prod/                 # Production environment configuration
├── main.tf                   # Main Terraform configuration
├── variables.tf              # Variable definitions
└── README.md                 # Project documentation
```

## Prerequisites

- Terraform v1.0.0 or newer
- AWS CLI configured with appropriate credentials
- kubectl (for interacting with the cluster after deployment)

## Features

- **Modular Design**: Separate modules for VPC, EKS, and security components
- **Multi-Environment Support**: Configurations for development, staging, and production environments
- **Security Best Practices**:
  - Private subnets for worker nodes
  - Security groups with least privilege access
  - KMS encryption for secrets
  - IAM roles with minimal permissions
- **High Availability**: Multiple AZs for production environment
- **Remote State Management**: S3 backend with DynamoDB locking

## Usage

### Initialize Terraform

For production environment:

```bash
cd /home/shyam/aws-terraform-eks
terraform init -backend-config=environments/prod/backend.tfvars
```

For staging environment:

```bash
cd /home/shyam/aws-terraform-eks
terraform init -backend-config=environments/stage/backend.tfvars
```

For development environment:

```bash
cd /home/shyam/aws-terraform-eks
terraform init -backend-config=environments/dev/backend.tfvars
```

### Plan and Apply

For production environment:

```bash
terraform plan -var-file=environments/prod/terraform.tfvars -out=tfplan
terraform apply tfplan
```

For staging environment:

```bash
terraform plan -var-file=environments/stage/terraform.tfvars -out=tfplan
terraform apply tfplan
```

For development environment:

```bash
terraform plan -var-file=environments/dev/terraform.tfvars -out=tfplan
terraform apply tfplan
```

### Configure kubectl

After the cluster is created, configure kubectl to connect to your cluster:

```bash
# For production
aws eks update-kubeconfig --name eks-prod-cluster --region us-east-1

# For staging
aws eks update-kubeconfig --name eks-stage-cluster --region us-east-1

# For development
aws eks update-kubeconfig --name eks-dev-cluster --region us-east-1
```

## Security Considerations

- **Network Security**: Worker nodes are placed in private subnets
- **API Server Access**: Configurable private/public access for the Kubernetes API server
- **Secret Encryption**: KMS encryption for Kubernetes secrets
- **IAM Security**: Least privilege IAM roles for cluster and node groups
- **Security Groups**: Restricted security group rules

## Cost Optimization

- Development environment uses:
  - Spot instances for cost savings
  - Single NAT gateway to reduce costs
  - Fewer and smaller nodes

- Production environment uses:
  - On-demand instances for reliability
  - Multiple NAT gateways for high availability
  - Right-sized nodes based on workload requirements

## Customization

You can customize the deployment by modifying the appropriate terraform.tfvars file in the environments directory.

## Important Notes

- Remember to replace placeholder values (like ACCOUNT_ID) with your actual AWS account information
- Review and adjust IAM permissions based on your organization's security requirements
- Consider enabling AWS Config and GuardDuty for additional security monitoring

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request
