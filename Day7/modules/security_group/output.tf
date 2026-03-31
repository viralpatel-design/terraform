
output "ec2_sg_id" {
  description = "EC2 security group ID — SSH open from 0.0.0.0/0"
  value       = aws_security_group.ec2_sg.id
}

output "rds_sg_id" {
  description = "RDS security group ID — port 3306 open from EC2 SG only"
  value       = aws_security_group.rds_sg.id
}