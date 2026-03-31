
variable "project" {
  description = "Project name prefix"
  type        = string
}

variable "env" {
  description = "Environment name (dev / staging / prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC_id"
  type        = string
}
 