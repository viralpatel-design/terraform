output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP of the EC2 bastion"
  value       = aws_instance.this.public_ip
}

output "ssm_public_key_path" {
  description = "SSM path for the SSH public key"
  value       = aws_ssm_parameter.public_key.name
}

output "ssm_private_key_path" {
  description = "SSM path for the SSH private key"
  value       = aws_ssm_parameter.private_key.name
}
