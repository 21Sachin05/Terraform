output "environment" {
  description = "Deployment environment for this Terraform run."
  value       = var.environment
}

output "vpc_id" {
  description = "ID of the provisioned VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the created public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the created private subnets."
  value       = module.vpc.private_subnet_ids
}

output "eks_cluster_endpoint" {
  description = "EKS cluster API endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_node_group_arn" {
  description = "ARN of the EKS managed node group."
  value       = module.eks.node_group_arn
}

output "ec2_instance_ids" {
  description = "IDs of provisioned EC2 instances."
  value       = module.ec2.ec2_instance_ids
}

output "ec2_security_group_id" {
  description = "Security group used by EC2 instances."
  value       = module.ec2.ec2_security_group_id
}
