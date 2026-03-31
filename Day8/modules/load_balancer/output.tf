# ============================================================
# Module Outputs
# ============================================================

# ── ALB Outputs ───────────────────────────────────────────────
output "alb_ids" {
  description = "Map of ALB IDs"
  value       = { for k, v in aws_lb.this : k => v.id }
}

output "alb_arns" {
  description = "Map of ALB ARNs"
  value       = { for k, v in aws_lb.this : k => v.arn }
}

output "alb_dns_names" {
  description = "Map of ALB DNS names"
  value       = { for k, v in aws_lb.this : k => v.dns_name }
}

output "alb_zone_ids" {
  description = "Map of ALB hosted zone IDs"
  value       = { for k, v in aws_lb.this : k => v.zone_id }
}
output "target_group_arns" {
  description = "Map of target group ARNs"
  value       = { for k, v in aws_lb_target_group.this : k => v.arn }
}

output "target_group_ids" {
  description = "Map of target group IDs"
  value       = { for k, v in aws_lb_target_group.this : k => v.id }
}

output "target_group_names" {
  description = "Map of target group names"
  value       = { for k, v in aws_lb_target_group.this : k => v.name }
}

# ── Listener Outputs ──────────────────────────────────────────
output "listener_arns" {
  description = "Map of listener ARNs"
  value       = { for k, v in aws_lb_listener.this : k => v.arn }
}

output "listener_ids" {
  description = "Map of listener IDs"
  value       = { for k, v in aws_lb_listener.this : k => v.id }
}

# ── Listener Rule Outputs ─────────────────────────────────────
output "listener_rule_arns" {
  description = "Map of listener rule ARNs"
  value       = { for k, v in aws_lb_listener_rule.this : k => v.arn }
}

output "listener_rule_ids" {
  description = "Map of listener rule IDs"
  value       = { for k, v in aws_lb_listener_rule.this : k => v.id }
}