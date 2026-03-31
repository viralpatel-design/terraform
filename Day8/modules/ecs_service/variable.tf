variable "ecs_services" {
  description = "Map of ECS service configurations"
  type = map(object({

    # ── Core ────────────────────────────────────────────────
    name                              = string
    ecs_cluster_id                    = string
    ecs_cluster_name                  = string
    task_definition_arn               = string
    desired_count                     = optional(number, 1)
    launch_type                       = optional(string, "FARGATE")
    health_check_grace_period_seconds = optional(number, 60)

    # ── Network ─────────────────────────────────────────────
    subnets          = list(string)
    security_groups  = list(string)
    assign_public_ip = optional(bool, false)

    # ── Load Balancer ───────────────────────────────────────
    load_balancers = optional(list(object({
      target_group_arn = string
      container_name   = string
      container_port   = number
    })), [])

    # ── Auto Scaling ────────────────────────────────────────
    enable_autoscaling        = optional(bool, false)
    asg_min_capacity          = optional(number, 1)
    asg_max_capacity          = optional(number, 4)
    cpu_target_tracking_value = optional(number, 60)
    scale_in_cooldown         = optional(number, 300)
    scale_out_cooldown        = optional(number, 300)

    # ── Tags ────────────────────────────────────────────────
    tags = optional(map(string), {})
  }))
  default = {}
}