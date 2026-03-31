
variable "environment" {
  description = "Environment name (e.g. dev, staging, prod)"
  type        = string
}

variable "key_name" {
  description = "Base name for the SSH key pair"
  type        = string
}

variable "ec2_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}
