
# ============================================================
# ASG - Application Auto Scaling for ECS Service
# Min: var.asg_min_capacity | Max: var.asg_max_capacity
# Scales on CPU utilization
# ============================================================

# ---------------------------------------------------------------
# Register ECS Service as a scalable target
# ---------------------------------------------------------------


resource "aws_appautoscaling_target" "ecs_service" {
  service_namespace  = "ecs"

  # Dynamically built from the actual cluster and service names — no hardcoding
  resource_id        = var.resource_id

  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = var.asg_min_capacity
  max_capacity       = var.asg_max_capacity

  
}

# ============================================================
# Scale OUT Policy — Add 1 task when CPU exceeds threshold
# ============================================================
resource "aws_appautoscaling_policy" "scale_out" {
  name               = "${var.project_name}-${var.environment}-scale-out"
  service_namespace  = aws_appautoscaling_target.ecs_service.service_namespace
  resource_id        = aws_appautoscaling_target.ecs_service.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_service.scalable_dimension
  policy_type        = "StepScaling"

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 300
    metric_aggregation_type = "Average"

    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = 1
    }
  }
}

# ============================================================
# Scale IN Policy — Remove 1 task when CPU drops below threshold
# ============================================================
resource "aws_appautoscaling_policy" "scale_in" {
  name               = "${var.project_name}-${var.environment}-scale-in"
  service_namespace  = aws_appautoscaling_target.ecs_service.service_namespace
  resource_id        = aws_appautoscaling_target.ecs_service.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_service.scalable_dimension
  policy_type        = "StepScaling"

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 300
    metric_aggregation_type = "Average"

    step_adjustment {
      metric_interval_upper_bound = 0
      scaling_adjustment          = -1
    }
  }
}

# ============================================================
# CloudWatch Alarm: HIGH CPU → triggers scale out
# ============================================================
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project_name}-${var.environment}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 65
  alarm_description   = "Scale out when average CPU > 60"

  # Dynamically reference the actual cluster and service names
  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  alarm_actions = [aws_appautoscaling_policy.scale_out.arn]

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# ============================================================
# CloudWatch Alarm: LOW CPU → triggers scale in
# ============================================================
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.project_name}-${var.environment}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 20
  alarm_description   = "Scale in when average CPU < 20"

  # Dynamically reference the actual cluster and service names
  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  alarm_actions = [aws_appautoscaling_policy.scale_in.arn]

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}