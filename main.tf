terraform {
  required_version = ">= 1.4"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

locals {
  tags = merge({
    Environment = var.environment
    Project     = "aws-infrastructure-automation"
  }, var.common_tags)
}

module "vpc" {
  source              = "./modules/vpc"
  cidr                = var.vpc_cidr
  azs                 = var.azs
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                = local.tags
}

module "iam" {
  source      = "./modules/iam"
  environment = var.environment
  tags        = local.tags
}

module "eks" {
  source            = "./modules/eks"
  cluster_name      = "${var.environment}-eks-cluster"
  vpc_id            = module.vpc.vpc_id
  subnet_ids        = module.vpc.private_subnet_ids
  cluster_role_arn  = module.iam.eks_cluster_role_arn
  node_role_arn     = module.iam.eks_node_role_arn
  tags              = local.tags
}

module "ec2" {
  source               = "./modules/ec2"
  vpc_id               = module.vpc.vpc_id
  subnet_id            = element(module.vpc.public_subnet_ids, 0)
  ami_id               = var.ec2_ami_id
  instance_type        = var.ec2_instance_type
  instance_count       = var.ec2_instance_count
  iam_instance_profile = module.iam.ec2_instance_profile_arn
  allowed_cidr         = var.ec2_allowed_cidr
  tags                 = local.tags
}
