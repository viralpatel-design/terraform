

# ─── Security Group: EC2 (Bastion) ────────────────────────────────────────────
# Allows SSH (22) from any IPv4 — used as bastion to reach private RDS
resource "aws_security_group" "ec2_sg" {
  name        = "${var.project}-${var.env}-ec2-sg"
  description = "Allow SSH from any IPv4 - bastion host"
  vpc_id      = var.vpc_id


  ingress {
    description = "SSH from anywhere (IPv4)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.env}-ec2-sg"
    Environment = var.env
  }
}

# ─── Security Group: RDS ──────────────────────────────────────────────────────
# Port 3306 open ONLY from the EC2 security group — not from the internet
resource "aws_security_group" "rds_sg" {
  name        = "${var.project}-${var.env}-rds-sg"
  description = "Allow MySQL 3306 only from EC2 security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MySQL 3306 from EC2 SG only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.env}-rds-sg"
    Environment = var.env
  }
} 