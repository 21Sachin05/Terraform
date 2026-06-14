# AWS Infrastructure Automation with Terraform

This project automates AWS infrastructure provisioning using reusable Terraform modules and an S3 remote backend.

## What this project builds

- VPC with public and private subnets
- NAT gateway and route tables
- EC2 instances with security group
- IAM roles and policies for EKS and EC2
- Managed EKS cluster with worker nodes
- Remote Terraform state stored in S3
- DynamoDB lock table for safe state locking
- Shared variables for multiple environments (`dev`, `staging`, `prod`)

## Project structure

- `main.tf` — root configuration calling reusable modules
- `variables.tf` — input variables for environment and resources
- `outputs.tf` — exported infrastructure values
- `backend.tf` — S3 remote backend and DynamoDB locking
- `modules/vpc/main.tf` — VPC, public/private subnets, NAT gateway, routes
- `modules/ec2/main.tf` — EC2 instances and security group
- `modules/iam/main.tf` — IAM roles and policies for EKS and EC2
- `modules/eks/main.tf` — EKS cluster and managed node group

## File-by-file explanation

### `main.tf`
The root file ties everything together.
- Configures the AWS provider with `aws_region` and `aws_profile`.
- Defines shared tags for all resources.
- Calls the reusable modules: `vpc`, `iam`, `eks`, and `ec2`.
- Passes module outputs between modules, such as VPC IDs and IAM role ARNs.

### `variables.tf`
Defines input variables for environment-specific and infrastructure settings.
- `environment`, `aws_region`, and `aws_profile` configure deployment context.
- VPC CIDR blocks, subnet CIDRs, and AZ choices control networking.
- EC2 options like AMI ID, instance type, instance count, and allowed CIDR make compute configurable.
- `common_tags` allows adding additional tags without changing code.

### `outputs.tf`
Exports key resource values after provisioning.
- Makes the VPC ID, subnet IDs, EKS endpoint, and EC2 instance details easy to access.
- Useful for other tooling or follow-up automation.

### `backend.tf`
Configures remote Terraform state storage.
- Uses S3 to store the `terraform.tfstate` file remotely.
- Configures DynamoDB for state locking, preventing multiple concurrent Terraform operations.
- Ensures safe collaboration and reproducible state.

### `modules/vpc/main.tf`
Builds the network layer.
- Creates a VPC, an internet gateway, and both public and private subnets.
- Creates a NAT gateway so private subnets can access the internet safely.
- Sets up public and private route tables and associates them with subnets.
- Outputs VPC and subnet IDs for use by other modules.

### `modules/iam/main.tf`
Builds required IAM roles and policies.
- Creates the EKS cluster role and worker node role.
- Attaches AWS managed EKS policies needed for cluster management and worker networking.
- Creates an EC2 instance profile from the node role so EC2 instances can assume appropriate permissions.
- Outputs the ARNs used by the EKS and EC2 modules.

### `modules/eks/main.tf`
Builds the EKS managed Kubernetes cluster.
- Creates the `aws_eks_cluster` resource using the supplied VPC subnets and IAM cluster role.
- Creates a managed `aws_eks_node_group` to run worker nodes.
- Uses private subnet IDs so cluster worker nodes run inside the VPC.
- Outputs the EKS endpoint and node group ARN.

### `modules/ec2/main.tf`
Builds basic compute resources.
- Creates a security group allowing SSH and HTTP access from a configurable CIDR.
- Launches EC2 instances in a public subnet with the specified AMI, instance type, and count.
- Attaches the IAM instance profile so EC2 can use IAM permissions if needed.
- Outputs EC2 instance IDs and the security group ID.

## How to use

1. Update `backend.tf` with your actual S3 bucket name and DynamoDB table.
2. Configure AWS credentials using `aws configure` or environment variables.
3. Run:

```bash
terraform init
terraform plan
terraform apply
```

4. To destroy resources:

```bash
terraform destroy
```

## Environment support

Change `var.environment` in `variables.tf` or create separate `terraform.tfvars` files for `dev`, `staging`, and `prod` to reuse the same infrastructure code across environments.

## Notes

- The S3 backend stores the Terraform state file remotely.
- DynamoDB is used only for state locking to prevent concurrent Terraform operations.
- This project is designed for reuse and automation, so infrastructure provisioning can be repeated reliably.

## Useful outputs

After `terraform apply`, the following values are available:

- `vpc_id`
- `public_subnet_ids`
- `private_subnet_ids`
- `eks_cluster_endpoint`
- `eks_node_group_arn`
- `ec2_instance_ids`
- `ec2_security_group_id`

## Deployment flow diagram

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
    |         - EKS roles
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
    - VPC IDs, subnet IDs
    - EKS endpoint
    - EC2 instance IDs
```
