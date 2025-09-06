# EKS Terraform Quick Reference

This document provides quick reference commands and operations for managing your EKS cluster.

## Terraform Commands

### Initialize Terraform
```bash
# Production
terraform init -backend-config=environments/prod/backend.tfvars

# Staging
terraform init -backend-config=environments/stage/backend.tfvars

# Development
terraform init -backend-config=environments/dev/backend.tfvars
```

### Plan Changes
```bash
# Production
terraform plan -var-file=environments/prod/terraform.tfvars -out=tfplan

# Staging
terraform plan -var-file=environments/stage/terraform.tfvars -out=tfplan

# Development
terraform plan -var-file=environments/dev/terraform.tfvars -out=tfplan
```

### Apply Changes
```bash
terraform apply tfplan
```

### Destroy Infrastructure
```bash
# Production (use with caution!)
terraform destroy -var-file=environments/prod/terraform.tfvars

# Staging (use with caution!)
terraform destroy -var-file=environments/stage/terraform.tfvars

# Development
terraform destroy -var-file=environments/dev/terraform.tfvars
```

## Kubectl Commands

### Configure kubectl
```bash
# Production
aws eks update-kubeconfig --name eks-prod-cluster --region us-east-1

# Staging
aws eks update-kubeconfig --name eks-stage-cluster --region us-east-1

# Development
aws eks update-kubeconfig --name eks-dev-cluster --region us-east-1
```

### Basic Cluster Operations
```bash
# Get nodes
kubectl get nodes

# Get pods across all namespaces
kubectl get pods --all-namespaces

# Get cluster info
kubectl cluster-info

# Get namespaces
kubectl get namespaces
```

### Deployment Management
```bash
# Deploy an application
kubectl apply -f your-deployment.yaml

# Scale a deployment
kubectl scale deployment/your-deployment --replicas=3

# Update a deployment
kubectl set image deployment/your-deployment container-name=new-image:tag

# Rollback a deployment
kubectl rollout undo deployment/your-deployment
```

### Logs and Debugging
```bash
# Get logs from a pod
kubectl logs pod-name

# Execute a command in a pod
kubectl exec -it pod-name -- /bin/bash

# Describe a resource
kubectl describe pod pod-name
kubectl describe node node-name
```

## AWS CLI Commands

### EKS Cluster Management
```bash
# List EKS clusters
aws eks list-clusters

# Describe EKS cluster
aws eks describe-cluster --name eks-prod-cluster

# Update EKS cluster version
aws eks update-cluster-version --name eks-prod-cluster --kubernetes-version 1.29
```

### Node Group Management
```bash
# List node groups
aws eks list-nodegroups --cluster-name eks-prod-cluster

# Describe node group
aws eks describe-nodegroup --cluster-name eks-prod-cluster --nodegroup-name app_nodes

# Update node group
aws eks update-nodegroup-config --cluster-name eks-prod-cluster --nodegroup-name app_nodes --scaling-config minSize=3,maxSize=6,desiredSize=3
```

### CloudWatch Logs
```bash
# Get log events
aws logs get-log-events --log-group-name /aws/eks/eks-prod-cluster/cluster --log-stream-name kube-apiserver-xxxxx

# Filter log events
aws logs filter-log-events --log-group-name /aws/eks/eks-prod-cluster/cluster --filter-pattern "Error"
```

## Common Modifications

### Add a New Node Group
Add to the appropriate terraform.tfvars file:

```hcl
eks_managed_node_groups = {
  # Existing node groups...
  
  new_node_group = {
    desired_size   = 2
    max_size       = 4
    min_size       = 2
    instance_types = ["m5.large"]
    capacity_type  = "ON_DEMAND"
    disk_size      = 100
    labels = {
      role = "new-role"
    }
  }
}
```

### Add a New IAM User/Role
Add to the appropriate terraform.tfvars file:

```hcl
aws_auth_users = [
  # Existing users...
  
  {
    userarn  = "arn:aws:iam::ACCOUNT_ID:user/new-user"
    username = "new-user"
    groups   = ["system:masters"]
  }
]
```

### Update Kubernetes Version
Update in the appropriate terraform.tfvars file:

```hcl
cluster_version = "1.29"  # Update to the desired version
```

## Monitoring and Maintenance

### Install Metrics Server
```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

### Install AWS Load Balancer Controller
```bash
helm repo add eks https://aws.github.io/eks-charts
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=eks-prod-cluster \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
```

### Install Cluster Autoscaler
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/autoscaler/master/cluster-autoscaler/cloudprovider/aws/examples/cluster-autoscaler-autodiscover.yaml
```

## Security Best Practices

1. Regularly update the EKS cluster version
2. Implement network policies to restrict pod-to-pod communication
3. Use RBAC to limit user permissions
4. Enable audit logging
5. Scan container images for vulnerabilities
6. Use secrets management solutions like AWS Secrets Manager or HashiCorp Vault
7. Implement pod security policies
8. Regularly rotate IAM credentials
