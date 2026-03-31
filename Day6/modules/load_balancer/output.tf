output "public_subnet_id_alb" {
  description = "List of public subnet IDs for the ALB"
  value       = var.public_subnet_ids
}

# Frontend container port
output "frontend_container_port" {
  description = "Port number that the frontend container listens on"
  value       = var.frontend_container_port
}

output "frontend_target_group_arn" {
  value       = aws_lb_target_group.frontend.arn
  description = "The ARN of the frontend target group"
}


output "http_listener_arn" {
  value       = aws_lb_listener.http.arn
  description = "The ARN of the HTTP listener"
}