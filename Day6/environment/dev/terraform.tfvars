# ============================================================
# Dev Environment — terraform.tfvars
# All environment-specific values live here.
# Never hardcode these anywhere else.
# ============================================================

# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
project_name = "myapp"
environment  = "dev"
aws_region   = "ap-south-1"

# ---------------------------------------------------------------
# VPC
# ---------------------------------------------------------------
vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = {
  "ap-south-1a" = "10.0.1.0/24"
  "ap-south-1b" = "10.0.2.0/24"
}

private_subnet_cidrs = {
  "ap-south-1a" = "10.0.11.0/24"
  "ap-south-1b" = "10.0.12.0/24"
}

# ---------------------------------------------------------------
# Containers
# ---------------------------------------------------------------
backend_container_name   = "backend"
backend_container_port   = 3000
backend_health_check_url = "http://localhost:3000/events"

frontend_container_name = "frontend"
frontend_container_port = 80

# ---------------------------------------------------------------
# Container Images (update with your ECR URIs)
# ---------------------------------------------------------------
backend_image  = "631259293984.dkr.ecr.ap-south-1.amazonaws.com/backend"
frontend_image = "631259293984.dkr.ecr.ap-south-1.amazonaws.com/frontend"


# ---------------------------------------------------------------
# ECS Service
# ---------------------------------------------------------------
desired_count = 1

# ---------------------------------------------------------------
# Auto Scaling
# ---------------------------------------------------------------
asg_min_capacity = 1
asg_max_capacity = 2 # keep costs low in dev

# ---------------------------------------------------------------
# CloudWatch
# ---------------------------------------------------------------
log_retention_days = 7 # short retention for dev





health_check_path = "/events"  # Add the path for the health check (adjust as needed)

task_cpu    = 2048
task_memory = 5120


