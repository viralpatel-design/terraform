# ============================================================
# Dev Environment — terraform.tfvars
# All environment-specific values live here.
# Never hardcode these anywhere else.
# ============================================================

# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
project_name = "myapp"
environment  = "dev"
aws_region   = "ap-south-1"

# ---------------------------------------------------------------
# VPC
# ---------------------------------------------------------------
vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = {
  "ap-south-1a" = "10.0.1.0/24"
  "ap-south-1b" = "10.0.2.0/24"
}

private_subnet_cidrs = {
  "ap-south-1a" = "10.0.11.0/24"
  "ap-south-1b" = "10.0.12.0/24"
}






log_retention_days = 14

ecs_tasks = {

  # --------------------------------------------------
  # TASK 1 → WITH HEALTH CHECK
  # --------------------------------------------------
  frontend = {
    family       = "frontend-task"
    cpu          = "1024"
    memory       = "2048"
    launch_type  = "FARGATE"
    network_mode = "awsvpc"

    tags = {
      Service = "frontend"
    }

    containers = [
      {
        name      = "frontend"
        image     = "631259293984.dkr.ecr.ap-south-1.amazonaws.com/frontend"
        essential = true

        port_mappings = [
          {
            container_port = 80
            protocol       = "tcp"
          }
        ]

        environment = [
          {
            name  = "ENV"
            value = "dev"
          }
        ]

        health_check = {
          command     = ["CMD-SHELL", "curl -f http://localhost:80/ || exit 1"]
          interval    = 30
          timeout     = 5
          retries     = 3
          startPeriod = 10
        }
      }
    ]
  }


  # --------------------------------------------------
  # TASK 2 → WITHOUT HEALTH CHECK
  # --------------------------------------------------
  backend = {
    family       = "backend-task"
    cpu          = "1024"
    memory       = "2048"
    launch_type  = "FARGATE"
    network_mode = "awsvpc"

    tags = {
      Service = "backend"
    }

    containers = [
      {
        name      = "backend"
        image     = "631259293984.dkr.ecr.ap-south-1.amazonaws.com/backend"
        essential = true

        port_mappings = [
          {
            container_port = 3000
            protocol       = "tcp"
          }
        ]

        environment = [
          {
            name  = "ENV"
            value = "dev"
          }
        ]
      }
    ]

  }
}

# ============================================================
# Load Balancer Configuration
# ============================================================

alb_load_balancers = {

  # ────────────────────────────────────────────────────────────
  # Main Application ALB
  # ────────────────────────────────────────────────────────────
  main = {

    # ── ALB Core ────────────────────────────────────────────────
    name                             = "my-project-prod-alb"
    load_balancer_type               = "application"
    internal                         = false
    idle_timeout                     = 60
    enable_deletion_protection       = false
    enable_cross_zone_load_balancing = true

    tags = {
      Name        = "my-project-dev-alb"
      Environment = "dev"
      Project     = "my-project"
      ManagedBy   = "Terraform"
    }

    # ── Target Groups ───────────────────────────────────────────
    target_groups = {

      frontend = {
        name        = "my-project-dev-frontend-tg"
        port        = 80
        protocol    = "HTTP"
        
        target_type = "ip"

        health_check_path                = "/"
        health_check_interval            = 30
        health_check_timeout             = 5
        health_check_healthy_threshold   = 2
        health_check_unhealthy_threshold = 2
        health_check_matcher             = "200-399"

        tags = {
          Name        = "my-project-dev-frontend-tg"
          Environment = "dev"
          Project     = "my-project"
          ManagedBy   = "Terraform"
        }
      }

      backend = {
        name        = "my-project-dev-backend-tg"
        port        = 3000
        protocol    = "HTTP"
        target_type = "ip"

        health_check_path                = "/events"
        health_check_interval            = 30
        health_check_timeout             = 5
        health_check_healthy_threshold   = 2
        health_check_unhealthy_threshold = 2
        health_check_matcher             = "200-399"

        tags = {
          Name        = "my-project-dev-backend-tg"
          Environment = "dev"
          Project     = "my-project"
          ManagedBy   = "Terraform"
        }
      }

     
    }

    # ── Listeners ───────────────────────────────────────────────
    listeners = {

      http = {
        port                     = 80
        protocol                 = "HTTP"
        default_target_group_key = "frontend" # forwards to frontend by default

        rules = {

          backend_events = {
            priority         = 20
            target_group_key = "backend"
            path_patterns    = ["/events/*"]
            host_headers     = []
            http_methods     = []
          }

        }
      }

      
    }
  }
}


# ============================================================
# ECS Services Configuration
# ============================================================
  
ecs_services = {
  frontend = {
    name                              = "myapp-dev-frontend"
    desired_count                     = 1
    launch_type                       = "FARGATE"
    health_check_grace_period_seconds = 60
    assign_public_ip                  = false

    # ── Auto Scaling ──────────────────────────────────────
    enable_autoscaling        = true
    asg_min_capacity          = 1
    asg_max_capacity          = 2
    cpu_target_tracking_value = 60    # keeps CPU around 60%

    # ── Load Balancer ─────────────────────────────────────
    load_balancer_config = [
      {
        target_group_key = "frontend"
        container_name   = "frontend"
        container_port   = 80
      }
    ]

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

  backend = {
    name                              = "myapp-dev-backend"
    desired_count                     = 1
    launch_type                       = "FARGATE"
    health_check_grace_period_seconds = 60
    assign_public_ip                  = false

    # ── Auto Scaling ──────────────────────────────────────
    enable_autoscaling        = true
    asg_min_capacity          = 1
    asg_max_capacity          = 2
    cpu_target_tracking_value = 60

    # ── Load Balancer ─────────────────────────────────────
    load_balancer_config = [
      {
        target_group_key = "backend"
        container_name   = "backend"
        container_port   = 3000
      }
    ]

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }
}




iam_roles = {

# ------------------------------------
# ECS Execution Role
# ------------------------------------

  ecs_execution_role = {

    name = "myapp-dev-ecs-execution-role"

    trust_policy_permissions = {
      ecs = {
        actions = ["sts:AssumeRole"]

        principals = [
          {
            type        = "Service"
            identifiers = ["ecs-tasks.amazonaws.com"]
          }
        ]
      }
    }

    policies = {
      execution ="arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    }

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

# ------------------------------------
# ECS Task Role
# ------------------------------------

  ecs_task_role = {

    name = "myapp-dev-ecs-task-role"

    trust_policy_permissions = {
      ecs = {
        actions = ["sts:AssumeRole"]

        principals = [
          {
            type        = "Service"
            identifiers = ["ecs-tasks.amazonaws.com"]
          }
        ]
      }
    }

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

# ------------------------------------
# ECS AutoScaling Role
# ------------------------------------

  ecs_autoscaling_role = {

    name = "myapp-dev-ecs-autoscaling-role"

    trust_policy_permissions = {
      autoscaling = {
        actions = ["sts:AssumeRole"]

        principals = [
          {
            type        = "Service"
            identifiers = ["application-autoscaling.amazonaws.com"]
          }
        ]
      }
    }

    policies = {
      autoscaling ="arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceAutoscaleRole"
    }

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

}