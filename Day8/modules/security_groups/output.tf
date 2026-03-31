output "sg_ids" {
  description = "Map of Security Group IDs created by this module"
  value       = { for k, sg in aws_security_group.this : k => sg.id }
}

# Output all security group names
output "sg_names" {
  description = "Map of Security Group names created by this module"
  value       = { for k, sg in aws_security_group.this : k => sg.name }
}





