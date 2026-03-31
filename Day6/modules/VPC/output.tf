output "vpc_id" {
  description = "The ID of the created VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = [for subnet in aws_subnet.public : subnet.id]
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = [for subnet in aws_subnet.private : subnet.id]
}


output "project_name" {
  description = "Project name used in this environment"
  value       = var.project_name
}

output "environment" {
  description = "Environment name (dev/staging/prod)"
  value       = var.environment
}