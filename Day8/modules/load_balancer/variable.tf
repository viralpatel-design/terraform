# ============================================================
# Module Variables
# ============================================================

variable "load_balancers" {
  description = "Map of load balancer configurations"
  type = map(object({

    # ── ALB Core ──────────────────────────────────────────────
    name                             = string
    load_balancer_type               = optional(string, "application")
    internal                         = optional(bool, false)
    subnets                          = list(string)
    security_groups                  = list(string)
    idle_timeout                     = optional(number, 60)
    enable_deletion_protection       = optional(bool, false)
    enable_cross_zone_load_balancing = optional(bool, true)
    tags                             = optional(map(string), {})

    # ── Target Groups ─────────────────────────────────────────
    target_groups = map(object({
      name        = string
      port        = number
      protocol    = optional(string, "HTTP")
      vpc_id      = string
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