variable "env" {
  description = "Environment name (dev / staging / prod)"
  type        = string
  default = "dev"
}

variable "project" {
  description = "Project name prefix"
  type        = string
}

variable "ami_id" {
  description = "The AMI ID for the instance"
  type        = string
  default     = "ami-12345678"  # Replace with your default AMI ID
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "public_subnet_id" {
  description = "ID of the public subnet where the EC2 instance will be launched"
  type        = string
}

variable "ec2_sg_id" {
  description = "Security group ID attached to the EC2 instance (SSH allowed from 0.0.0.0/0)"
  type        = string
}