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

variable "asg_min_capacity" {
  description = "Minimum number of ECS tasks for Auto Scaling"
  type        = number
  default     = 1
}

variable "asg_max_capacity" {
  description = "Maximum number of ECS tasks for Auto Scaling"
  type        = number
  default     = 4
}
variable "resource_id" {
  description = "App Auto Scaling resource ID for the ECS service. Format: service/<cluster_name>/<service_name>"
  type        = string
}

# variables.tf

variable "ecs_cluster_name" {
  description = "The name of the ECS cluster"
  type        = string
}

variable "ecs_service_name" {
  description = "The name of the ECS service"
  type        = string
}