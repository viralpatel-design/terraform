# ─────────────────────────────────────────────
# VPC Outputs
# ─────────────────────────────────────────────
output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.vpc.private_subnet_id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.vpc.internet_gateway_id
}

# ─────────────────────────────────────────────
# Security Group Outputs
# ─────────────────────────────────────────────
output "bastion_security_group_id" {
  description = "Security group ID of the Bastion host"
  value       = module.security_group.bastion_sg_id
}

output "private_security_group_id" {
  description = "Security group ID of the private instance"
  value       = module.security_group.private_sg_id
}

# ─────────────────────────────────────────────
# EC2 Outputs
# ─────────────────────────────────────────────
output "bastion_public_ip" {
  description = "Public IP of the Bastion host — SSH entry point"
  value       = module.ec2.bastion_public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the Bastion host"
  value       = module.ec2.bastion_instance_id
}

output "private_instance_id" {
  description = "Instance ID of the private EC2 instance"
  value       = module.ec2.private_instance_id
}

output "private_instance_private_ip" {
  description = "Private IP of the private EC2 instance"
  value       = module.ec2.private_instance_private_ip
}

# ─────────────────────────────────────────────
# SSH Helper
# ─────────────────────────────────────────────
output "ssh_to_bastion" {
  description = "Command to SSH into the Bastion host"
  value       = "ssh -i ${var.bastion_key_name}.pem ec2-user@${module.ec2.bastion_public_ip}"
}

output "ssh_to_private_via_bastion" {
  description = "Command to SSH into private instance through Bastion (ProxyJump)"
  value       = "ssh -i ${var.private_key_name}.pem -o ProxyJump=ec2-user@${module.ec2.bastion_public_ip} ec2-user@${module.ec2.private_instance_private_ip}"
}