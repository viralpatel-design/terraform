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
  description = "ID of the VPC where all resources will be created"
  type        = string
}


variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS Fargate tasks (minimum 2 for HA)"
  type        = list(string)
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
# ECS Service Configuration
# ---------------------------------------------------------------
variable "desired_count" {
  description = "Initial number of tasks the ECS service should run"
  type        = number
}
# ---------------------------------------------------------------

variable "ecs_cluster_id" {
  description = "The ECS cluster ID"
  type        = string
}

variable "task_definition_arn" {
  description = "The ARN of the ECS task definition"
  type        = string
}

variable "ecs_security_group_ids" {
  description = "The list of ECS security group IDs"
  type        = list(string)
}


# ============================================================
# Variables for Target Group and Load Balancer Listener ARNs
# ============================================================

variable "frontend_target_group_arn" {
  description = "The ARN of the frontend target group"
  type        = string
}

variable "http_listener_arn" {
  description = "The ARN of the HTTP listener"
  type        = string
}