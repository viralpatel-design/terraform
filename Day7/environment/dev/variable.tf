# ─── General ────────────────────────────────────────────────────────────────────
variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project" {
  description = "Project name used as resource prefix"
  type        = string
}

variable "env" {
  description = "Environment name"
  type        = string
}

# ─── Network ─────────────────────────────────────────────────────────────────────
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
}

variable "public_subnet_az" {
  description = "Public subnet availability zone"
  type        = string
}

variable "private_subnets" {
  description = "Private subnet configuration"

  type = map(object({
    cidr = string
    az   = string
  }))
}

# ─── EC2 ─────────────────────────────────────────────────────────────────────────

variable "ami_id" {
  description = "The AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}



variable "db_name" {
  description = "Initial RDS database name"
  type        = string
}

variable "db_username" {
  description = "RDS master username — password is AWS-managed"
  type        = string
  sensitive   = true
}
