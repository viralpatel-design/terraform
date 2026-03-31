# ============================================================
#  VPC
# ============================================================
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ============================================================
#  Public Subnets — one per AZ in Mumbai (ap-south-1)
#  for_each loops over public_subnet_cidrs map
#  key   = AZ name  (e.g. "ap-south-1a")
#  value = CIDR     (e.g. "10.0.1.0/24")
# ============================================================
resource "aws_subnet" "public" {
  for_each = var.public_subnet_cidrs

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-public-subnet-${each.key}"
    Environment = var.environment
    Type        = "Public"
    AZ          = each.key
  }
}

# ============================================================
#  Private Subnets — one per AZ in Mumbai (ap-south-1)
#  for_each loops over private_subnet_cidrs map
#  key   = AZ name  (e.g. "ap-south-1a")
#  value = CIDR     (e.g. "10.0.11.0/24")
# ============================================================
resource "aws_subnet" "private" {
  for_each = var.private_subnet_cidrs

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = false

  tags = {
    Name        = "${var.project_name}-${var.environment}-private-subnet-${each.key}"
    Environment = var.environment
    Type        = "Private"
    AZ          = each.key
  }
}

# ============================================================
#  Internet Gateway
#  Attached to VPC — gives public subnets internet access
# ============================================================
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project_name}-${var.environment}-igw"
    Environment = var.environment
  }
}

# ============================================================
#  Public Route Table
#  Single shared route table for all public subnets
#  Routes 0.0.0.0/0 → Internet Gateway
# ============================================================
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-public-rt"
    Environment = var.environment
  }
}

# ============================================================
#  Private Route Table
#  Single shared route table for all private subnets
#  Local traffic only — no internet route
# ============================================================
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project_name}-${var.environment}-private-rt"
    Environment = var.environment
  }
}

# ============================================================
#  Associate ALL public subnets → public route table
#  for_each uses same keys as public subnets (AZ names)
# ============================================================
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# ============================================================
#  Associate ALL private subnets → private route table
#  for_each uses same keys as private subnets (AZ names)
# ============================================================
resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}