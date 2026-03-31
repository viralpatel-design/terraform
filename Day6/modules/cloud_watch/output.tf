output "cloudwatch_log_ecs" {
  value       = aws_cloudwatch_log_group.ecs.name
  description = "The name of the CloudWatch Log Group for ECS"
}