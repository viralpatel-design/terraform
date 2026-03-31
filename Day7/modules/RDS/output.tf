
output "rds_address" {
  description = "RDS hostname only (without port)"
  value       = aws_db_instance.mysql.address
}

output "rds_port" {
  description = "RDS port (3306 for MySQL)"
  value       = aws_db_instance.mysql.port
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = aws_db_instance.mysql.identifier
}

output "db_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.mysql.db_name
}

output "db_username" {
  description = "Master DB username"
  value       = aws_db_instance.mysql.username
  sensitive   = true
}
