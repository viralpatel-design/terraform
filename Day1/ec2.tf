# ─── Fetch SSH Public Key from Secrets Manager ───
data "aws_secretsmanager_secret" "ssh_key" {
  name = /terraform/ssh-key"
}

data "aws_secretsmanager_secret_version" "ssh_key" {
  secret_id = data.aws_secretsmanager_secret.ssh_key.id
}

# ─── Key Pair ───
resource "aws_key_pair" "this" {
  key_name   = "dev-ec2-keypair"
  public_key = data.aws_secretsmanager_secret_version.ssh_key.secret_string
}

# Use Default VPC
resource "aws_default_vpc" "default" {
  tags = {
    Name = "Default VPC"
  }
}

# Security Group
resource "aws_security_group" "web_ssh_sg" {
  name        = "terraform_web_ssh_sg"
  description = "Allow SSH, HTTP, and HTTPS traffic"
  vpc_id      = aws_default_vpc.default.id

  # SSH access
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Consider restricting to your IP
  }

  # HTTP access
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS access
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Web-SSH-SG"
    Environment = "Dev"
  }
}

# EC2 Instance
resource "aws_instance" "web_server" {
  ami           = "ami-019715e0d74f695be"  # Verify this AMI ID for your region
  instance_type = "t3.micro"
  key_name      = aws_key_pair.this.key_name
  
  # CORRECTED: Use vpc_security_group_ids instead of security_group
  vpc_security_group_ids = [aws_security_group.web_ssh_sg.id]

  # Root volume configuration
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
    # KMS key is optional - remove if you don't have one set up
    # kms_key_id = "arn:aws:kms:region:account-id:key/key-id"
  }

  tags = {
    Name        = "Demo-Web-Server"
  }
}