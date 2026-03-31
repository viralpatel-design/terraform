
variable "log_retention_days" {
  description = "Number of days to retain ECS container logs in CloudWatch"
  type        = number
}

variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

