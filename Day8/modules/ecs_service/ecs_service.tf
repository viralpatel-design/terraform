resource "aws_ecs_service" "this" {
  for_each = var.ecs_services

  name            = each.value.name
  cluster         = each.value.ecs_cluster_id
  task_definition = each.value.task_definition_arn
  desired_count   = each.value.desired_count
  launch_type     = each.value.launch_type

  health_check_grace_period_seconds = each.value.health_check_grace_period_seconds

  network_configuration {
    subnets          = each.value.subnets
    security_groups  = each.value.security_groups
    assign_public_ip = each.value.assign_public_ip
  }

  dynamic "load_balancer" {
    for_each = each.value.load_balancers
    content {
      target_group_arn = load_balancer.value.target_group_arn
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
    }
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(
    {
      Name      = each.value.name
      ManagedBy = "Terraform"
    },
    each.value.tags
  )
}

# ============================================================
# Auto Scaling — Scalable Target
# ============================================================

resource "aws_appautoscaling_target" "this" {
  for_each = {
    for k, v in var.ecs_services : k => v
    if v.enable_autoscaling == true
  }

  service_namespace  = "ecs"
  resource_id        = "service/${each.value.ecs_cluster_name}/${each.value.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = each.value.asg_min_capacity
  max_capacity       = each.value.asg_max_capacity

  depends_on = [aws_ecs_service.this]
}

# ============================================================
# Auto Scaling — CPU Target Tracking
# ============================================================

resource "aws_appautoscaling_policy" "cpu_tracking" {
  for_each = {
    for k, v in var.ecs_services : k => v
    if v.enable_autoscaling == true
  }

  name               = "${each.value.name}-cpu-target-tracking"
  service_namespace  = aws_appautoscaling_target.this[each.key].service_namespace
  resource_id        = aws_appautoscaling_target.this[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.this[each.key].scalable_dimension
  policy_type        = "TargetTrackingScaling"

  target_tracking_scaling_policy_configuration {
    target_value       = each.value.cpu_target_tracking_value
    scale_in_cooldown  = each.value.scale_in_cooldown
    scale_out_cooldown = each.value.scale_out_cooldown

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}