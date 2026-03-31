variable "private_subnet_ids" {
  description = "Private subnet IDs for DB subnet group"
  type        = list(string)
}
variable "rds_sg_id" {
  description = "Security group ID for RDS — port 3306 open from EC2 SG only"
  type        = string
}

variable "db_name" {
  description = "Initial database name created inside the RDS instance"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Master DB username. Password is AWS-managed — no password variable required."
  type        = string
  sensitive   = true
}

# NOTE: No db_password variable.
# AWS generates and stores the password automatically in Secrets Manager
# when manage_master_user_password = true is set on the RDS instance.



variable "project" {
  description = "Project name prefix used in resource naming"
  type        = string
}

variable "env" {
  description = "Environment name (dev / staging / prod)"
  type        = string
}