
module "vpc" {
  source = "../../modules/VPC"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
} 
 
# ---------------------------------------------------------------
# 2. Security Groups
#    Inputs:  vpc_id ← vpc module
#    Outputs: alb_sg_id, ecs_sg_id
# ---------------------------------------------------------------
# ECS SGs dynamically created
# ---------------------------------------------------------------
# main.tf
# ---------------------------------------------------------------

module "alb_sg" {
  source = "../../modules/security_groups"

  sg_definitions = {
    alb = {
      name     = "alb-sg"
      description = "Alb sg"
      vpc_id      = module.vpc.vpc_id


      ingress = [
        {
          description     = "Allow HTTP from internet"
          from_port       = 80
          to_port         = 80
          protocol        = "tcp"
          cidr_blocks     = ["0.0.0.0/0"]
          security_groups = []
        }
      ]

      egress = [
        {
          description     = "Allow all outbound"
          from_port       = 0
          to_port         = 0
          protocol        = "-1"
          cidr_blocks     = ["0.0.0.0/0"]
          security_groups = []
        }
      ]
    }
  }
}



# ---- Module 2: ECS Security Groups ----

module "ecs_sg" {
  source = "../../modules/security_groups"

  sg_definitions = {
    frontend = {
      name        = "ecs-sg"
      description = "ecs sg"
      vpc_id      = module.vpc.vpc_id

      ingress = [
        {
          description     = "Allow port 80 from ALB"
          from_port       = 80
          to_port         = 80
          protocol        = "tcp"
          cidr_blocks     = []
          security_groups = [module.alb_sg.sg_ids["alb"]]

        }
      ]

      egress = [
        {
          description     = "Allow all outbound"
          from_port       = 0
          to_port         = 0
          protocol        = "-1"
          cidr_blocks     = ["0.0.0.0/0"]
          security_groups = []
        }
      ]
    }

    backend = {
      name        = "backend-sg"
      description = "ECS backend tasks"
      vpc_id      = module.vpc.vpc_id

      ingress = [
        {
          description     = "Allow port 3000 from ALB"
          from_port       = 3000
          to_port         = 3000
          protocol        = "tcp"
          cidr_blocks     = []
          security_groups = [module.alb_sg.sg_ids["alb"]]
        }
      ]

      egress = [
        {
          description     = "Allow all outbound"
          from_port       = 0
          to_port         = 0
          protocol        = "-1"
          cidr_blocks     = ["0.0.0.0/0"]
          security_groups = []
        }
      ]
    }
  }
}

# ---------------------------------------------------------------
# 3. IAM Roles
#    Outputs: execution_role_arn, task_role_arn
# ---------------------------------------------------------------
module "iam_roles" {

  source = "../../modules/iam_role"

  iam_roles = var.iam_roles
}


# ---------------------------------------------------------------
# 5. ECS Cluster
#    Outputs: cluster_id, cluster_name
# ---------------------------------------------------------------
module "ecs_cluster" {
  source = "../../modules/ecs_cluster"

  project_name = var.project_name
  environment  = var.environment
} 

# ---------------------------------------------------------------
# 6. ECS Task Definition
#    Inputs:  execution_role_arn, task_role_arn ← iam_role module
#             log_group_name                    ← cloud_watch module
#    Outputs: task_definition_arn
# ---------------------------------------------------------------
# ============================================================
# ECS Task Definition Module
# ============================================================
module "ecs_tasks" {
  source   = "../../modules/ecs_task"
  for_each = var.ecs_tasks
 
  ecs_tasks = {
    (each.key) = {
      family             = each.value.family
      cpu                = each.value.cpu
      memory             = each.value.memory
      launch_type        = each.value.launch_type
      network_mode       = each.value.network_mode
      execution_role_arn = module.iam_roles.role_arns["ecs_execution_role"]
      task_role_arn      = module.iam_roles.role_arns["ecs_task_role"]
      tags               = each.value.tags
      containers         = each.value.containers
    }
  }

  environment        = var.environment
  aws_region         = var.aws_region
  log_retention_days = var.log_retention_days
}

# ---------------------------------------------------------------
# 7. Load Balancer
#    Inputs:  vpc_id, public_subnet_ids ← vpc module
#             alb_sg_id                 ← security_groups module
#    Outputs: target_group_arn, http_listener_arn, alb_dns_name
# ---------------------------------------------------------------
# ============================================================
# ALB Module Call
# ============================================================
# ============================================================
# Locals — inject module outputs into load_balancers var
# ============================================================
 
# ============================================================
# ALB Module
# ============================================================
module "load_balancer" {
  source   = "../../modules/load_balancer"
  for_each = var.alb_load_balancers

  load_balancers = {
    (each.key) = {

      # ── ALB Core ──────────────────────────────────────────────
      name                             = each.value.name
      load_balancer_type               = each.value.load_balancer_type
      internal                         = each.value.internal
      subnets                          = each.value.internal ? module.vpc.private_subnet_ids : module.vpc.public_subnet_ids
      security_groups                  = [module.alb_sg.sg_ids["alb"]]
      idle_timeout                     = each.value.idle_timeout
      enable_deletion_protection       = each.value.enable_deletion_protection
      enable_cross_zone_load_balancing = each.value.enable_cross_zone_load_balancing
      tags                             = each.value.tags

      # ── Target Groups ─────────────────────────────────────────
      target_groups = {
        for tg_key, tg in each.value.target_groups : tg_key => {
          name                             = tg.name
          port                             = tg.port
          protocol                         = tg.protocol
          vpc_id                           = module.vpc.vpc_id
          target_type                      = tg.target_type
          health_check_path                = tg.health_check_path
          health_check_interval            = tg.health_check_interval
          health_check_timeout             = tg.health_check_timeout
          health_check_healthy_threshold   = tg.health_check_healthy_threshold
          health_check_unhealthy_threshold = tg.health_check_unhealthy_threshold
          health_check_matcher             = tg.health_check_matcher
          tags                             = tg.tags
        }
      }

      # ── Listeners ─────────────────────────────────────────────
      listeners = {
        for listener_key, listener in each.value.listeners : listener_key => {
          port                     = listener.port
          protocol                 = listener.protocol
          default_target_group_key = listener.default_target_group_key
          rules = {
            for rule_key, rule in listener.rules : rule_key => {
              priority         = rule.priority
              target_group_key = rule.target_group_key
              path_patterns    = rule.path_patterns
              host_headers     = rule.host_headers
              http_methods     = rule.http_methods
            }
          }
        }
      }
    }
  }
}

# ---------------------------------------------------------------
# 8. ECS Service
#    Inputs:  cluster_id          ← ecs_cluster module
#             task_definition_arn ← ecs_task module
#             private_subnet_ids  ← vpc module
#             ecs_sg_id           ← security_groups module
#             target_group_arn,
#             http_listener_arn   ← load_balancer module
#    Outputs: service_name
# ---------------------------------------------------------------
# ============================================================
# ECS Service Module Call
# ============================================================
module "ecs_service" {
  source   = "../../modules/ecs_service"
  for_each = var.ecs_services

  ecs_services = {
    (each.key) = {
      # ── Core ──────────────────────────────────────────────
      name                              = each.value.name
      ecs_cluster_id                    = module.ecs_cluster.ecs_cluster_id
      ecs_cluster_name                  = module.ecs_cluster.cluster_name
      task_definition_arn               = module.ecs_tasks[each.key].task_definition_arns[each.key]
      desired_count                     = each.value.desired_count
      launch_type                       = each.value.launch_type
      health_check_grace_period_seconds = each.value.health_check_grace_period_seconds

      # ── Network ───────────────────────────────────────────
      subnets          = module.vpc.private_subnet_ids
      security_groups  = [module.ecs_sg.sg_ids[each.key]]
      assign_public_ip = each.value.assign_public_ip

      # ── Load Balancer ─────────────────────────────────────
      load_balancers = [
        for lb in each.value.load_balancer_config : {
          target_group_arn = module.load_balancer["main"].target_group_arns["main-${lb.target_group_key}"]
          container_name   = lb.container_name
          container_port   = lb.container_port
        }
      ]

      # ── Auto Scaling ──────────────────────────────────────
      enable_autoscaling        = each.value.enable_autoscaling
      asg_min_capacity          = each.value.asg_min_capacity
      asg_max_capacity          = each.value.asg_max_capacity
      cpu_target_tracking_value = each.value.cpu_target_tracking_value
      scale_in_cooldown         = each.value.scale_in_cooldown
      scale_out_cooldown        = each.value.scale_out_cooldown

      # ── Tags ──────────────────────────────────────────────
      tags = each.value.tags
    }
  }
}