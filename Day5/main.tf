# ─────────────────────────────────────────────
# VPC Module
# Creates: VPC, Public Subnet, Private Subnet,
#          Internet Gateway, Route Tables
# ─────────────────────────────────────────────
module "vpc" {
  source = "./modules/vpc"

  project_name        = var.project_name
  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}

# ─────────────────────────────────────────────
# Security Group Module
# Creates: Bastion SG (SSH from internet)
#          Private SG  (SSH only from Bastion)
# ─────────────────────────────────────────────
module "security_group" {
  source = "./modules/security_group"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
}

# ─────────────────────────────────────────────
# EC2 Module
# Creates: Bastion Host (public subnet, public IP)
#          Private Instance (private subnet, no public IP)
# ─────────────────────────────────────────────
module "ec2" {
  source = "./modules/ec2"

  project_name              = var.project_name
  environment               = var.environment
  ami_id                    = var.ami_id
  instance_type             = var.instance_type
  public_subnet_id          = module.vpc.public_subnet_id
  private_subnet_id         = module.vpc.private_subnet_id
  bastion_security_group_id = module.security_group.bastion_sg_id
  private_security_group_id = module.security_group.private_sg_id
  bastion_key_name          = var.bastion_key_name
  private_key_name          = var.private_key_name
}