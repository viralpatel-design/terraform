# ─── SSH Key Generation ────────────────────────────────────────────────────────
resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}


# ─── Automatically create 'provisioned' folder ────────────────────────────────
resource "null_resource" "create_provisioned_folder" {
  provisioner "local-exec" {
    command = "mkdir -p ${path.module}/provisioned"
  }
}

# Save private key locally (gitignored)
resource "local_file" "private_key" {
  content         = tls_private_key.this.private_key_pem
  filename        = "${path.module}/provisioned/${var.key_name}.pem"
  file_permission = "0600"

  depends_on = [tls_private_key.this]
}

# ─── SSM Parameter (Public Key) ────────────────────────────────────────────────
resource "aws_ssm_parameter" "public_key" {
  name        = "/ec2/${var.environment}/${var.key_name}/public_key"
  description = "SSH public key for ${var.key_name}"
  type        = "SecureString"
  value       = tls_private_key.this.public_key_openssh

  tags = local.common_tags
   depends_on = [tls_private_key.this]
}

# ─── EC2 Key Pair (reads from SSM) ─────────────────────────────────────────────
resource "aws_key_pair" "this" {
  key_name   = "${var.environment}-${var.key_name}"
  public_key = aws_ssm_parameter.public_key.value  # SSM must exist first (implicit dep)

  tags = local.common_tags

  depends_on = [tls_private_key.this]
}


# ─── Security Group ───
resource "aws_security_group" "this" {
  name        = "${var.environment}-ec2-sg"
  description = "Security group for ${var.environment} EC2 instance"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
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
    Name        = "${var.environment}-ec2-sg"
    Environment = var.environment
  }
}



# ─── EC2 Instance ──────────────────────────────────────────────────────────────
resource "aws_instance" "this" {
  
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [aws_security_group.this.id]

  tags = {
  Name        = "${var.ec2_name}"
  Environment = var.environment
}


# ─── Lifecycle rules ────────────────────────────────────────────────────────
  lifecycle {
    
    # Create before destroying old instance
    #create_before_destroy = true

    # Prevent accidental destroy
    #prevent_destroy = true

    # Ignore manual tag changes
    ignore_changes = [ami]

    # Stop apply if not in prod environment
    precondition {
      condition     = var.environment == "dev"
      error_message = "This EC2 can only be deployed in the 'dev' environment. Current environment: ${var.environment}"
    }

    # Postcondition example: EC2 should be running
    postcondition {
      condition     = self.instance_state == "running"
      error_message = "EC2 was created but is not in running state. Check AWS console."
    }
  }
  depends_on = [aws_key_pair.this]
}
