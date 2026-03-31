variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
}

variable "public_subnet_az" {
  description = "Availability zone for public subnet"
  type        = string
}

variable "private_subnets" {
  description = "Private subnet configurations"

  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "project" {
  description = "Project name"
  type        = string
}

variable "env" {
  description = "Environment name"
  type        = string
}