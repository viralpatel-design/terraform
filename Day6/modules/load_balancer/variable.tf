
variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where all resources will be created"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB (minimum 2 for HA)."
  type        = list(string)
}

variable "frontend_container_port" {
  description = "Port the frontend container listens on (e.g. 80)"
  type        = number
}

variable "alb_sg_id" {
  description = "The ID of the Security Group for the ALB"
  type        = list(string)
}

variable "health_check_path" {
  description = "The path for health check in the target group"
  type        = string
}