# ============================================================
# IAM Roles for ECS
# ============================================================

# ---------------------------------------------------------------
# ECS Task Execution Role
# Used by the ECS agent to:
#   - Pull images from ECR
#   - Write logs to CloudWatch
#   - Fetch secrets from SSM / Secrets Manager (if needed)
# ---------------------------------------------------------------
resource "aws_iam_role" "ecs_execution_role" {
  name        = "${var.project_name}-${var.environment}-ecs-execution-role"
  description = "Allows ECS agent to pull ECR images and push logs to CloudWatch"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-execution-role"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Attach AWS managed policy for ECS task execution
resource "aws_iam_role_policy_attachment" "ecs_execution_role_policy" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ---------------------------------------------------------------
# ECS Task Role
# Used by the running application containers to access AWS services
# e.g., S3, DynamoDB, SQS, Secrets Manager
# ---------------------------------------------------------------
resource "aws_iam_role" "ecs_task_role" {
  name        = "${var.project_name}-${var.environment}-ecs-task-role"
  description = "Permissions granted to application containers at runtime"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-task-role"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# ---------------------------------------------------------------
# IAM Role for ECS Auto Scaling
# Allows Application Auto Scaling to modify ECS service desired count
# ---------------------------------------------------------------
resource "aws_iam_role" "ecs_autoscaling_role" {
  name        = "${var.project_name}-${var.environment}-ecs-autoscaling-role"
  description = "Allows Application Auto Scaling to scale ECS service"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "application-autoscaling.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-autoscaling-role"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_autoscaling_role_policy" {
  role       = aws_iam_role.ecs_autoscaling_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceAutoscaleRole"
}