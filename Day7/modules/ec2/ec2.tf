# ─── SSH Key Generation ────────────────────────────────────────────────────────
resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# ─── SSM Parameter: Public Key ────────────────────────────────────────────────
resource "aws_ssm_parameter" "public_key" {
  name        = "/ec2/${var.env}/${var.project}-keypair/public_key"
  description = "SSH public key for ${var.project}-${var.env} keypair"
  type        = "SecureString"
  value       = tls_private_key.this.public_key_openssh

  tags = {
    Name        = "${var.project}-${var.env}-public-key"
    Environment = var.env
  }

  depends_on = [tls_private_key.this]
}

# ─── SSM Parameter: Private Key ───────────────────────────────────────────────
resource "aws_ssm_parameter" "private_key" {
  name        = "/ec2/${var.env}/${var.project}-keypair/private_key"
  description = "SSH private key for ${var.project}-${var.env} — handle with care"
  type        = "SecureString"
  value       = tls_private_key.this.private_key_pem

  tags = {
    Name        = "${var.project}-${var.env}-private-key"
    Environment = var.env
  }

  depends_on = [tls_private_key.this]
}

# ─── EC2 Key Pair (uses public key from SSM) ──────────────────────────────────
resource "aws_key_pair" "this" {
  key_name   = "${var.project}-${var.env}-keypair"
  public_key = aws_ssm_parameter.public_key.value

  tags = {
    Name        = "${var.project}-${var.env}-keypair"
    Environment = var.env
  }

  depends_on = [aws_ssm_parameter.public_key]
}

# ─── EC2 Instance ─────────────────────────────────────────────────────────────
resource "aws_instance" "this" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.this.key_name
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.ec2_sg_id]
  associate_public_ip_address = true

  # Minimal root volume (free-tier eligible)
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    delete_on_termination = true
  }
 
  tags = {
    Name        = "${var.project}-${var.env}-bastion"
    Environment = var.env
  }
  depends_on = [aws_key_pair.this]
}