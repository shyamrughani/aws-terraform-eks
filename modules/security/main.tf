resource "aws_security_group" "cluster" {
  name        = "eks-cluster-${var.environment}"
  description = "EKS cluster security group"
  vpc_id      = var.vpc_id
  
  tags = merge(
    {
      "Name" = "eks-cluster-${var.environment}"
    },
    var.tags
  )
}

resource "aws_security_group_rule" "cluster_egress" {
  description       = "Allow cluster egress access to the Internet"
  protocol          = "-1"
  security_group_id = aws_security_group.cluster.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "cluster_ingress_https" {
  description       = "Allow pods to communicate with the EKS cluster API"
  protocol          = "tcp"
  security_group_id = aws_security_group.cluster.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 443
  to_port           = 443
  type              = "ingress"
}

resource "aws_security_group" "node" {
  name        = "eks-node-${var.environment}"
  description = "Security group for all nodes in the cluster"
  vpc_id      = var.vpc_id
  
  tags = merge(
    {
      "Name"                                      = "eks-node-${var.environment}"
      "kubernetes.io/cluster/eks-cluster-${var.environment}" = "owned"
    },
    var.tags
  )
}

resource "aws_security_group_rule" "node_egress" {
  description       = "Allow node egress access to the Internet"
  protocol          = "-1"
  security_group_id = aws_security_group.node.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "node_ingress_self" {
  description              = "Allow nodes to communicate with each other"
  protocol                 = "-1"
  security_group_id        = aws_security_group.node.id
  source_security_group_id = aws_security_group.node.id
  from_port                = 0
  to_port                  = 65535
  type                     = "ingress"
}

resource "aws_security_group_rule" "node_ingress_cluster" {
  description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
  protocol                 = "tcp"
  security_group_id        = aws_security_group.node.id
  source_security_group_id = aws_security_group.cluster.id
  from_port                = 1025
  to_port                  = 65535
  type                     = "ingress"
}

resource "aws_security_group_rule" "cluster_ingress_node_https" {
  description              = "Allow pods to communicate with the cluster API Server"
  protocol                 = "tcp"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.node.id
  from_port                = 443
  to_port                  = 443
  type                     = "ingress"
}

# KMS key for EKS secrets encryption
resource "aws_kms_key" "eks" {
  description             = "EKS Secret Encryption Key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  
  tags = merge(
    {
      "Name" = "eks-secrets-${var.environment}"
    },
    var.tags
  )
}

resource "aws_kms_alias" "eks" {
  name          = "alias/eks-secrets-${var.environment}"
  target_key_id = aws_kms_key.eks.key_id
}
