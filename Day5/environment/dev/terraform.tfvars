# ============================================================
#  DEV — Mumbai (ap-south-1) — All 3 AZs
# ============================================================
aws_region   = "ap-south-1"
project_name = "myapp"
environment  = "dev"

vpc_cidr = "10.0.0.0/16"

# Public subnet — one per AZ
public_subnet_cidrs = {
  "ap-south-1a" = "10.0.1.0/24"
  "ap-south-1b" = "10.0.2.0/24"
  "ap-south-1c" = "10.0.3.0/24"
}

# Private subnet — one per AZ
private_subnet_cidrs = {
  "ap-south-1a" = "10.0.11.0/24"
  "ap-south-1b" = "10.0.12.0/24"
  "ap-south-1c" = "10.0.13.0/24"
}