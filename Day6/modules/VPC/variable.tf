# ============================================================
#  Project Information
# ============================================================

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

# ============================================================
#  VPC Configuration
# ============================================================

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

# ============================================================
#  Public Subnets
#  Map of AZ => CIDR
#  Example:
#  {
#    ap-south-1a = "10.0.1.0/24"
#    ap-south-1b = "10.0.2.0/24"
#    ap-south-1c = "10.0.3.0/24"
#  }
# ============================================================

variable "public_subnet_cidrs" {
  description = "Map of availability zone to public subnet CIDR"
  type        = map(string)
}

# ============================================================
#  Private Subnets
#  Map of AZ => CIDR
#  Example:
#  {
#    ap-south-1a = "10.0.11.0/24"
#    ap-south-1b = "10.0.12.0/24"
#    ap-south-1c = "10.0.13.0/24"
#  }
# ============================================================

variable "private_subnet_cidrs" {
  description = "Map of availability zone to private subnet CIDR"
  type        = map(string)
}











