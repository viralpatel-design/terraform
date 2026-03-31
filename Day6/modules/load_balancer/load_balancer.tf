# ============================================================
# Load Balancer - ALB, Target Group, Listener
# ============================================================

# ---------------------------------------------------------------
# Application Load Balancer
# Internet-facing, lives in public subnets
# ---------------------------------------------------------------
resource "aws_lb" "this" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = var.alb_sg_id
  subnets            = var.public_subnet_ids

  
  enable_cross_zone_load_balancing = true
  idle_timeout                     = 120

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# ---------------------------------------------------------------
# Target Group for Frontend Container
# target_type = "ip" is mandatory for Fargate (awsvpc network mode)
# Health check on /events path
# ---------------------------------------------------------------
resource "aws_lb_target_group" "frontend" {
  name        = "${var.project_name}-${var.environment}-tg"
  port        = var.frontend_container_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
  path     = var.health_check_path
  protocol = "HTTP"
  matcher  = "200"
}

  # Allow in-place replacement when modifying TG attributes
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-tg"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# ---------------------------------------------------------------
# HTTP Listener - Port 80
# Forwards all traffic to the frontend target group
# ---------------------------------------------------------------
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-http-listener"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}