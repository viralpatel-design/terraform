# ============================================================
# ECS Task Definition
# 1 task = 2 containers: backend (port 3000) + frontend (port 80)
# Frontend depends on backend START before it launches
# ============================================================

resource "aws_ecs_task_definition" "this" {
  family                   = "${var.project_name}-${var.environment}-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  execution_role_arn       = var.ecs_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  
  
  
  cpu    = var.task_cpu
  memory = var.task_memory

  container_definitions = jsonencode([

    # -------------------------------------------------------
    # Backend Container
    # Starts first — frontend depends on this via dependsOn
    # -------------------------------------------------------
    {
      name      = var.backend_container_name
      image     = var.backend_image
      essential = true

      portMappings = [
        {
          containerPort = var.backend_container_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = var.cloudwatch_log_group_name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = var.backend_container_name
        }
      }

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f ${var.backend_health_check_url} || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }


    },

    # -------------------------------------------------------
    # Frontend Container
    # Waits for backend to START before launching
    # -------------------------------------------------------
    {
      name      = var.frontend_container_name
      image     = var.frontend_image
      essential = true

      dependsOn = [
        {
          containerName = var.backend_container_name
          condition     = "START"
        }
      ]

      portMappings = [
        {
          containerPort = var.frontend_container_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = var.cloudwatch_log_group_name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = var.frontend_container_name
        }
      }

    }
  ])

  tags = {
    Name        = "${var.project_name}-${var.environment}-task"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}