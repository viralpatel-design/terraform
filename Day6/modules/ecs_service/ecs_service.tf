# ============================================================
# ECS Service + Auto Scaling (ASG)
# ============================================================

# ---------------------------------------------------------------
# ECS Service
# Runs tasks in private subnets, fronted by the ALB
# ---------------------------------------------------------------
resource "aws_ecs_service" "this" {
  name            = "${var.project_name}-${var.environment}-service"
  cluster         = var.ecs_cluster_id
  task_definition = var.task_definition_arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  # Wait for ALB health checks to pass before marking deployment complete
  health_check_grace_period_seconds = 120

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = var.ecs_security_group_ids
    assign_public_ip = false
  }

  # Register the frontend container with the ALB target group
  load_balancer {
    target_group_arn = var.frontend_target_group_arn
    container_name   = var.frontend_container_name
    container_port   = var.frontend_container_port
  }

  

  # Prevent Terraform from reverting manual task definition or desired_count changes
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-service"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
