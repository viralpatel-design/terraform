# ─────────────────────────────────────────────
# General
# ─────────────────────────────────────────────
aws_region   = "us-east-1"
project_name = "vpc-project"
environment  = "dev"

# ─────────────────────────────────────────────
# VPC / Networking
# ─────────────────────────────────────────────
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"
availability_zone   = "us-east-1a"

# ─────────────────────────────────────────────
# EC2
# ─────────────────────────────────────────────
ami_id        = "ami-0c02fb55956c7d316" # Amazon Linux 2 – us-east-1
instance_type = "t2.micro"

# ⚠️  Replace with your actual key pair names in AWS
bastion_key_name = "bastion-key"
private_key_name = "private-key"