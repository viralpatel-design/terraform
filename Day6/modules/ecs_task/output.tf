
# Frontend container name
output "frontend_container_name" {
  description = "The name of the frontend container in this ECS task"
  value       = var.frontend_container_name
}

# Frontend container port
output "frontend_container_port" {
  description = "The port number that the frontend container listens on"
  value       = var.frontend_container_port
}

output "ecs_task_definition_arn" {
  value = aws_ecs_task_definition.this.arn
  description = "The ARN of the ECS task definition"
}