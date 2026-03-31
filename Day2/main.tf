# ─── Fetch SSH Public Key from SSM Parameter Store ───
data "aws_ssm_parameter" "ssh_key" {
  name            = var.ssh_secret_name
  with_decryption = true
}

# ─── Key Pair ───
resource "aws_key_pair" "this" {
  key_name   = "${var.env}-ec2-keypair"
  public_key = trimspace(data.aws_ssm_parameter.ssh_key.value)
}

# ─── Security Group ───
resource "aws_security_group" "this" {
  name        = "${var.env}-ec2-sg"
  description = "Security group for ${var.env} EC2 instance"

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
    Name        = "${var.env}-ec2-sg"
    Environment = var.env
  }
}

# ─── EC2 Instance ───
resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [aws_security_group.this.id]

  root_block_device {
    volume_size = var.volume_size
    volume_type = "gp3"
  }

  tags = {
    Name        = "${var.env}-ec2-instance"
    Environment = var.env
  }
}