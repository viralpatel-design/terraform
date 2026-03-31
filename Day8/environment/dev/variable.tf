
# ---------------------------------------------------------------
# Common — used by every module
# ---------------------------------------------------------------
variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region where resources will be deployed (e.g. ap-south-1)"
  type        = string
}

# ---------------------------------------------------------------
# VPC
# ---------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Map of AZ to public subnet CIDR — e.g. { ap-south-1a = '10.0.1.0/24' }"
  type        = map(string)
}

variable "private_subnet_cidrs" {
  description = "Map of AZ to private subnet CIDR — e.g. { ap-south-1a = '10.0.11.0/24' }"
  type        = map(string)
}








variable "log_retention_days" {
  type    = number
  default = 7
}

variable "ecs_tasks" {
  type = map(object({

    family       = string
    cpu          = string
    memory       = string
    launch_type  = string
    network_mode = string

    tags = map(string)

    containers = list(object({
      name      = string
      image     = string
      essential = bool

      port_mappings = optional(list(object({
        container_port = number
        protocol       = string
      })))

      depends_on = optional(list(object({
        containerName = string
        condition     = string
      })))

      environment = optional(list(object({
        name  = string
        value = string
      })))

      health_check = optional(object({
        command     = list(string)
        interval    = number
        timeout     = number
        retries     = number
        startPeriod = number
      }))
    }))
  }))
}








# ============================================================
# Root Variables
# ============================================================




# ============================================================
# Module Variables
# ============================================================

variable "alb_load_balancers" {
  description = "Map of load balancer configurations"
  type = map(object({

    # ── ALB Core ──────────────────────────────────────────────
    name                             = string
    load_balancer_type               = optional(string, "application")
    internal                         = optional(bool, false)
    idle_timeout                     = optional(number, 60)
    enable_deletion_protection       = optional(bool, false)
    enable_cross_zone_load_balancing = optional(bool, true)
    tags                             = optional(map(string), {})

    # ── Target Groups ─────────────────────────────────────────
    target_groups = map(object({
      name        = string
      port        = number
      protocol    = optional(string, "HTTP")
      target_type = optional(string, "ip")

      health_check_path                = optional(string, "/")
      health_check_interval            = optional(number, 30)
      health_check_timeout             = optional(number, 5)
      health_check_healthy_threshold   = optional(number, 2)
      health_check_unhealthy_threshold = optional(number, 2)
      health_check_matcher             = optional(string, "200-399")

      tags = optional(map(string), {})
    }))

    # ── Listeners ─────────────────────────────────────────────
    listeners = map(object({
      port                     = number
      protocol                 = optional(string, "HTTP")
      default_target_group_key = string

      # ── Listener Rules ──────────────────────────────────────
      rules = optional(map(object({
        priority         = number
        target_group_key = string
        path_patterns    = optional(list(string), [])
        host_headers     = optional(list(string), [])
        http_methods     = optional(list(string), [])
      })), {})
    }))
  }))
  default = {}
}




# ============================================================
# Root Variables
# ============================================================
variable "ecs_services" {
  description = "Map of ECS service configurations"
  type = map(object({

    # ── Core ────────────────────────────────────────────────
    name                              = string
    desired_count                     = optional(number, 1)
    launch_type                       = optional(string, "FARGATE")
    health_check_grace_period_seconds = optional(number, 60)

    # ── Network ─────────────────────────────────────────────
    assign_public_ip = optional(bool, false)

    # ── Load Balancer ───────────────────────────────────────
    load_balancer_config = optional(list(object({
      target_group_key = string
      container_name   = string
      container_port   = number
    })), [])

    # ── Auto Scaling ────────────────────────────────────────
    enable_autoscaling        = optional(bool, false)
    asg_min_capacity          = optional(number, 1)
    asg_max_capacity          = optional(number, 4)
    cpu_target_tracking_value = optional(number, 60)   # ← add
    scale_in_cooldown         = optional(number, 300)  # ← add
    scale_out_cooldown        = optional(number, 300)  # ← add

    # ── Tags ────────────────────────────────────────────────
    tags = optional(map(string), {})
  }))
  default = {}
}


variable "iam_roles" {
  description = "Map of IAM role definitions — supports multiple roles, optional conditions, any number of policies"
  type = map(object({

    # ---- Role Name ----
    name = string

    # ---- Trust Policy ----
    trust_policy_permissions = map(object({
      actions = list(string)
      principals = list(object({
        type        = string
        identifiers = list(string)
      }))
      # condition is fully optional — omit it or pass empty list []
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))

    # ---- Policies — add any number of policies ----
    # key = friendly name, value = policy ARN
    policies = optional(map(string), {})

    # ---- Tags are optional ----
    tags = optional(map(string), {})
  }))
  default = {}
}


