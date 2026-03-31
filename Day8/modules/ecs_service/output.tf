# ============================================================
# ECS Service Outputs
# ============================================================

output "service_ids" {
  description = "Map of ECS service IDs"
  value = {
    for k, v in aws_ecs_service.this : k => v.id
  }
}

output "service_names" {
  description = "Map of ECS service names"
  value = {
    for k, v in aws_ecs_service.this : k => v.name
  }
}

output "service_arns" {
  description = "Map of ECS service ARNs"
  value = {
    for k, v in aws_ecs_service.this : k => v.id
  }
}

output "cluster_arns" {
  description = "Map of cluster ARNs the services are deployed to"
  value = {
    for k, v in aws_ecs_service.this : k => v.cluster
  }
}

# ============================================================
# Auto Scaling Outputs
# ============================================================

output "autoscaling_target_resource_ids" {
  description = "Map of autoscaling scalable target resource IDs"
  value = {
    for k, v in aws_appautoscaling_target.this : k => v.resource_id
  }
}

output "autoscaling_target_min_capacity" {
  description = "Map of autoscaling minimum capacity per service"
  value = {
    for k, v in aws_appautoscaling_target.this : k => v.min_capacity
  }
}

output "autoscaling_target_max_capacity" {
  description = "Map of autoscaling maximum capacity per service"
  value = {
    for k, v in aws_appautoscaling_target.this : k => v.max_capacity
  }
}

output "autoscaling_policy_arns" {
  description = "Map of CPU target tracking policy ARNs"
  value = {
    for k, v in aws_appautoscaling_policy.cpu_tracking : k => v.arn
  }
}

output "autoscaling_policy_names" {
  description = "Map of CPU target tracking policy names"
  value = {
    for k, v in aws_appautoscaling_policy.cpu_tracking : k => v.name
  }
}