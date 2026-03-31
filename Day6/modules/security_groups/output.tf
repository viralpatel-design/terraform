output "alb_security_group_id" {
  value       = aws_security_group.alb_sg.id  # The ID of the ALB security group
  description = "The ID of the ALB security group"
}
output "ecs_security_group_id" {
  value       = aws_security_group.ecs_sg.id
  description = "The ID of the ECS tasks security group"
}


