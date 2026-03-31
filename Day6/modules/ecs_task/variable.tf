# ============================================================
# ECS Task Definition Variables
# ============================================================

# Project and Environment
variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g., dev, prod)"
  type        = string
}

# Container Configuration
variable "backend_container_name" {
  description = "The name of the backend container"
  type        = string
}

variable "frontend_container_name" {
  description = "The name of the frontend container"
  type        = string
}

# Backend Container Settings
variable "backend_image" {
  description = "Docker image for the backend container"
  type        = string
}

variable "backend_container_port" {
  description = "Port on which the backend container will listen"
  type        = number
  default     = 3000
}

variable "backend_health_check_url" {
  description = "URL for health checking of the backend container"
  type        = string
}

# Frontend Container Settings
variable "frontend_image" {
  description = "Docker image for the frontend container"
  type        = string
}

variable "frontend_container_port" {
  description = "Port on which the frontend container will listen"
  type        = number
  default     = 80
}

# AWS Region for CloudWatch Logs
variable "aws_region" {
  description = "The AWS region where the resources are being created"
  type        = string
}




variable "ecs_execution_role_arn" {
  description = "The ARN of the ECS execution role"
  type        = string
}

variable "ecs_task_role_arn" {
  description = "The ARN of the ECS task role"
  type        = string
}


variable "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch Log Group for ECS"
  type        = string
}


variable "task_cpu" {
  description = "Total CPU units for the task. Minimum for Fargate is 256 (.25 vCPU). Valid values: 256, 512, 1024, 2048, 4096."
  type        = number
}

variable "task_memory" {
  description = "Total memory (MiB) for the task. Minimum for Fargate is 512 MiB. Must be a valid value for the chosen task_cpu."
  type        = number
}