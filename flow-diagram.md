# Terraform Project Flow Diagram

This file explains the end-to-end flow of the AWS Infrastructure Automation Terraform project.

## Flow Diagram

```text
[ Start ]
    |
    v
[ terraform init ]
    |
    v
[ S3 backend setup ] <--- S3 stores state
    |                DynamoDB stores lock records
    v
[ Root configuration ]
    |
    +--> [ VPC module ]
    |         - VPC
    |         - public/private subnets
    |         - NAT gateway
    |         - route tables
    |
    +--> [ IAM module ]
    |         - EKS cluster role
    |         - EKS node role
    |         - EC2 instance profile
    |
    +--> [ EKS module ]
    |         - Managed EKS cluster
    |         - Node group
    |
    +--> [ EC2 module ]
              - EC2 instances
              - Security group
    |
    v
[ Outputs ]
    - VPC IDs
    - Subnet IDs
    - EKS endpoint
    - EC2 instance IDs
```

## Explanation

- `terraform init` initializes the project and configures the remote backend.
- The S3 backend stores the shared `terraform.tfstate` file.
- DynamoDB is used only for state locking, preventing concurrent Terraform runs on the same state.
- The root `main.tf` file orchestrates the modules and passes inputs/outputs between them.
- The `vpc` module creates the network architecture.
- The `iam` module creates the IAM roles and policies needed by EKS and EC2.
- The `eks` module creates the managed Kubernetes cluster and its worker nodes.
- The `ec2` module launches EC2 instances with a security group.
- Finally, Terraform outputs key resource IDs and endpoints.
