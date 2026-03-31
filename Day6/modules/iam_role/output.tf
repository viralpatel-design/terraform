# ============================================================
# Outputs for IAM Roles
# ============================================================


output "execution_role_arn" {
  description = "The ARN of the ECS Task Execution Role"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "task_role_arn" {
  description = "The ARN of the ECS Task Role"
  value       = aws_iam_role.ecs_task_role.arn
}

# Output for ECS Task Role Name
output "ecs_task_role_name" {
  description = "The name of the ECS Task Role"
  value       = aws_iam_role.ecs_task_role.name
}

# Output for ECS Auto Scaling Role ARN
output "ecs_autoscaling_role_arn" {
  description = "The ARN of the ECS Auto Scaling Role"
  value       = aws_iam_role.ecs_autoscaling_role.arn
}

# Output for ECS Auto Scaling Role Name
output "ecs_autoscaling_role_name" {
  description = "The name of the ECS Auto Scaling Role"
  value       = aws_iam_role.ecs_autoscaling_role.name
}
