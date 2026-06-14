variable "vpc_id" {
  description = "ID of the VPC where EC2 instances will be launched."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for EC2 instance placement."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for EC2 instances."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "instance_count" {
  description = "Number of EC2 instances to create."
  type        = number
}

variable "iam_instance_profile" {
  description = "IAM instance profile ARN for EC2 instances."
  type        = string
}

variable "allowed_cidr" {
  description = "CIDR range allowed to access the EC2 instance security group."
  type        = string
}

variable "tags" {
  description = "Tags to apply to EC2 resources."
  type        = map(string)
}

resource "aws_security_group" "ec2_sg" {
  name        = "${var.tags.Environment}-ec2-sg"
  description = "Security group for EC2 instances."
  vpc_id      = var.vpc_id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, { Name = "${var.tags.Environment}-ec2-sg" })
}

resource "aws_instance" "web" {
  count                 = var.instance_count
  ami                   = var.ami_id
  instance_type         = var.instance_type
  subnet_id             = var.subnet_id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  iam_instance_profile  = var.iam_instance_profile
  associate_public_ip_address = true
  tags = merge(var.tags, { Name = "${var.tags.Environment}-ec2-${count.index + 1}" })
}

output "ec2_instance_ids" {
  value = aws_instance.web[*].id
}

output "ec2_security_group_id" {
  value = aws_security_group.ec2_sg.id
}
