# ============================================================
# Dev Environment — variable.tf
# Single declaration for every variable used across all modules.
# Values are set in terraform.tfvars.
# ============================================================

# ---------------------------------------------------------------
# Common — used by every module
# ---------------------------------------------------------------
variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region where resources will be deployed (e.g. ap-south-1)"
  type        = string
}

# ---------------------------------------------------------------
# VPC
# ---------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Map of AZ to public subnet CIDR — e.g. { ap-south-1a = '10.0.1.0/24' }"
  type        = map(string)
}

variable "private_subnet_cidrs" {
  description = "Map of AZ to private subnet CIDR — e.g. { ap-south-1a = '10.0.11.0/24' }"
  type        = map(string)
}

# ---------------------------------------------------------------
# Container Names & Ports
# ---------------------------------------------------------------
variable "backend_container_name" {
  description = "Name of the backend container"
  type        = string
}

variable "backend_container_port" {
  description = "Port the backend container listens on (e.g. 3000)"
  type        = number
}

variable "backend_health_check_url" {
  description = "Full URL for the backend health check (e.g. http://localhost:3000/health)"
  type        = string
}

variable "frontend_container_name" {
  description = "Name of the frontend container"
  type        = string
}

variable "frontend_container_port" {
  description = "Port the frontend container listens on (e.g. 80)"
  type        = number
}

# ---------------------------------------------------------------
# Container Images
# ---------------------------------------------------------------
variable "backend_image" {
  description = "Full ECR image URI for the backend container"
  type        = string
}

variable "frontend_image" {
  description = "Full ECR image URI for the frontend container"
  type        = string
}

# ---------------------------------------------------------------
# ECS Service
# ---------------------------------------------------------------
variable "desired_count" {
  description = "Initial number of ECS tasks to run"
  type        = number
}

# ---------------------------------------------------------------
# Auto Scaling
# ---------------------------------------------------------------
variable "asg_min_capacity" {
  description = "Minimum number of ECS tasks"
  type        = number
  default     = 1
}

variable "asg_max_capacity" {
  description = "Maximum number of ECS tasks"
  type        = number
  default     = 4
}


# ---------------------------------------------------------------
# CloudWatch
# ---------------------------------------------------------------
variable "log_retention_days" {
  description = "Number of days to retain ECS logs in CloudWatch"
  type        = number
  default     = 7
}



variable "health_check_path" {
  description = "The path for health check in the target group"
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