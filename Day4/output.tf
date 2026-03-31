output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.this.public_ip
}

output "key_pair_name" {
  description = "EC2 key pair name"
  value       = aws_key_pair.this.key_name
}

output "ssm_public_key_path" {
  description = "SSM parameter path where public key is stored"
  value       = aws_ssm_parameter.public_key.name
}

output "private_key_local_path" {
  description = "Local path to the generated private key"
  value       = local_file.private_key.filename
}