terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "aws-infrastructure-automation/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

provider "aws" {
  region = var.aws_region
}
