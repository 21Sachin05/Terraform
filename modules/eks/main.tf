variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the EKS cluster will be deployed."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets used by the EKS cluster."
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "IAM role ARN for the EKS cluster."
  type        = string
}

variable "node_role_arn" {
  description = "IAM role ARN for the EKS node group."
  type        = string
}

variable "tags" {
  description = "Tags to apply to EKS resources."
  type        = map(string)
}

resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn

  vpc_config {
    subnet_ids = var.subnet_ids
  }

  tags = merge(var.tags, { Name = var.cluster_name })

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}

resource "aws_eks_node_group" "nodes" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-node-group"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 1
  }

  tags = merge(var.tags, { Name = "${var.cluster_name}-node-group" })
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "node_group_arn" {
  value = aws_eks_node_group.nodes.arn
}
