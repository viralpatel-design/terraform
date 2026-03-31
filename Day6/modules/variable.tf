# ============================================================
# ECS Module Variables
# Covers: VPC/SG, ALB, IAM, ECS Cluster, Task, Service, ASG
# No default values - all must be supplied by the caller
# ============================================================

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

variable "aws_region" {
  description = "AWS region where resources will be deployed (e.g. ap-south-1)"
  type        = string
}

# ---------------------------------------------------------------
# Networking (supplied from VPC module outputs)
# ---------------------------------------------------------------
variable "vpc_id" {
  description = "ID of the VPC where all resources will be created"
  type        = string
}

variable "public_subnet_id_alb" {
  description = "List of public subnet IDs for the ALB (minimum 2 for HA)"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS Fargate tasks (minimum 2 for HA)"
  type        = list(string)
}

# ---------------------------------------------------------------
# ALB Health Check
# ---------------------------------------------------------------
variable "health_check_path" {
  description = "HTTP path the ALB uses to health check the frontend container (e.g. /events)"
  type        = string
}

# ---------------------------------------------------------------
# CloudWatch Logs
# ---------------------------------------------------------------
variable "log_retention_days" {
  description = "Number of days to retain ECS container logs in CloudWatch"
  type        = number
}

# ---------------------------------------------------------------
# Container Images
# ---------------------------------------------------------------
variable "backend_image" {
  description = "Full ECR image URI for the backend container (e.g. 123456.dkr.ecr.ap-south-1.amazonaws.com/backend:latest)"
  type        = string
}

variable "frontend_image" {
  description = "Full ECR image URI for the frontend container (e.g. 123456.dkr.ecr.ap-south-1.amazonaws.com/frontend:latest)"
  type        = string
}

# ---------------------------------------------------------------
# Container Names & Ports
# ---------------------------------------------------------------
variable "backend_container_name" {
  description = "Name of the backend container (used in dependsOn and log stream prefix)"
  type        = string
}

variable "backend_container_port" {
  description = "Port the backend container listens on (e.g. 3000)"
  type        = number
}

variable "backend_health_check_path" {
  description = "HTTP path for the backend container health check (e.g. /health)"
  type        = string
}

variable "frontend_container_name" {
  description = "Name of the frontend container (registered with ALB target group)"
  type        = string
}

variable "frontend_container_port" {
  description = "Port the frontend container listens on (e.g. 80)"
  type        = number
}

# ---------------------------------------------------------------
# Container Resource Allocation
# Total backend_cpu + frontend_cpu must be <= task_cpu
# Total backend_memory + frontend_memory must be <= task_memory
# ---------------------------------------------------------------
variable "task_cpu" {
  description = "Total vCPU units for the task (shared by all containers). 256/512/1024/2048/4096"
  type        = number
}

variable "task_memory" {
  description = "Total memory (MiB) for the task (shared by all containers)"
  type        = number
}

# ---------------------------------------------------------------
# ECS Service Configuration
# ---------------------------------------------------------------
variable "desired_count" {
  description = "Initial number of tasks the ECS service should run"
  type        = number
}



# ---------------------------------------------------------------
# Auto Scaling (ASG)
# ---------------------------------------------------------------
# ---------------------------------------------------------------
# Auto Scaling (ASG)
# ---------------------------------------------------------------

variable "asg_min_capacity" {
  description = "Minimum number of ECS tasks the ASG will maintain"
  type        = number
}

variable "asg_max_capacity" {
  description = "Maximum number of ECS tasks the ASG can scale up to"
  type        = number
}