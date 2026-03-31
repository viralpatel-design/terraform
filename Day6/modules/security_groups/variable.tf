
# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where all security groups will be created"
  type        = string
}