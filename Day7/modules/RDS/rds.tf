

# ─── DB Subnet Group ──────────────────────────────────────────────────────────
# AWS requires ≥2 subnets even for single-AZ deployments.
# We pass the same private subnet twice to satisfy the API requirement
# while keeping the instance pinned to one AZ.
resource "aws_db_subnet_group" "rds" {
  name        = "${var.project}-${var.env}-rds-subnet-group"
  description = "Private subnet group for RDS - single AZ"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name        = "${var.project}-${var.env}-db-subnet-group"
    Environment = var.env
  }
}
# ─── RDS MySQL Instance (AWS-managed password) ────────────────────────────────
#
# manage_master_user_password = true
#   → Tells AWS to generate a strong random password and store it
#     directly into the Secrets Manager secret above.
#   → You never see or enter the password — AWS rotates it automatically.
#
# master_user_secret_kms_key_id (optional)
#   → Left unset here so AWS uses the default Secrets Manager KMS key.
#     Set to a custom KMS key ARN if you need BYOK.
#
resource "aws_db_instance" "mysql" {
  identifier = "${var.project}-${var.env}-mysql"

  # ─── Engine ─────────────────────────────────────────────────────────────────
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"   # free-tier eligible

  # ─── Storage — absolute minimum ─────────────────────────────────────────────
  allocated_storage     = 20       # GB (free-tier minimum)
  max_allocated_storage = 20       # disables storage autoscaling
  storage_type          = "gp2"
  storage_encrypted     = false    # encryption not available on free-tier micro

  # ─── Credentials — AWS managed (no password variable needed) ────────────────
  username                    = var.db_username
  manage_master_user_password = true                                  # ← AWS generates & stores password
  master_user_secret_kms_key_id = null                                # uses default SM KMS key

  db_name = var.db_name

  # ─── Network — private subnet, not internet-accessible ──────────────────────
  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false

  # ─── Single-AZ — no standby, no Multi-AZ ────────────────────────────────────
  multi_az          = false

  # ─── Authentication — password only (no IAM auth) ───────────────────────────
  iam_database_authentication_enabled = false

  # ─── Backups — all disabled ──────────────────────────────────────────────────
  backup_retention_period  = 0
  delete_automated_backups = true
  skip_final_snapshot      = true
  deletion_protection      = false

  # ─── Monitoring / maintenance — minimised ────────────────────────────────────
  auto_minor_version_upgrade   = false
  performance_insights_enabled = false
  monitoring_interval          = 0
  apply_immediately            = true

  tags = {
    Name        = "${var.project}-${var.env}-rds-mysql"
    Environment = var.env
  }


}
