# ─── General ──────────────────────────────────────────────────────────────────
aws_region = "ap-south-1"
project    = "myapp"
env        = "dev"

# ─── Network ──────────────────────────────────────────────────────────────────
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"
public_subnet_az   = "ap-south-1a"

private_subnets = {
  private-1 = {
    cidr = "10.0.2.0/24"
    az   = "ap-south-1a"
  }

  private-2 = {
    cidr = "10.0.3.0/24"
    az   = "ap-south-1b"
  }

  private-3 = {
    cidr = "10.0.4.0/24"
    az   = "ap-south-1c"
  }
}



# ─── EC2 ──────────────────────────────────────────────────────────────────────
instance_type = "t2.micro"
ami_id        = "ami-0f58b397bc5c1f2e8"
# SSH key is auto-generated — no need to create a key pair manually.
# After apply:
#   Private key in SSM : /ec2/dev/dev-bastion/private_key
#   Public  key in SSM : /ec2/dev/dev-bastion/public_key
#   Local .pem file    : modules/EC2/provisioned/dev-bastion.pem

# ─── RDS ──────────────────────────────────────────────────────────────────────
db_name     = "devdb"
db_username = "adminuser" # ← choose your username
