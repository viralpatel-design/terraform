# ============================================================
# Application Load Balancer
# ============================================================

resource "aws_lb" "this" {
  for_each = var.load_balancers

  name               = each.value.name
  load_balancer_type = each.value.load_balancer_type
  internal           = each.value.internal
  subnets            = each.value.subnets
  security_groups    = each.value.security_groups

  idle_timeout                     = each.value.idle_timeout
  enable_deletion_protection       = each.value.enable_deletion_protection
  enable_cross_zone_load_balancing = each.value.enable_cross_zone_load_balancing

  tags = merge(
    {
      Name      = each.value.name
      ManagedBy = "Terraform"
    },
    each.value.tags
  )
}

# ============================================================
# Target Groups
# ============================================================

resource "aws_lb_target_group" "this" {
  for_each = {
    for tg in flatten([
      for lb_key, lb in var.load_balancers : [
        for tg_key, tg in lb.target_groups : {
          key      = "${lb_key}-${tg_key}"
          lb_key   = lb_key
          tg_key   = tg_key
          name     = tg.name
          port     = tg.port
          protocol = tg.protocol
          vpc_id   = tg.vpc_id
          target_type = tg.target_type

          health_check_path                = tg.health_check_path
          health_check_interval            = tg.health_check_interval
          health_check_timeout             = tg.health_check_timeout
          health_check_healthy_threshold   = tg.health_check_healthy_threshold
          health_check_unhealthy_threshold = tg.health_check_unhealthy_threshold
          health_check_matcher             = tg.health_check_matcher

          tags = tg.tags
        }
      ]
    ]) : tg.key => tg
  }

  name        = each.value.name
  port        = each.value.port
  protocol    = each.value.protocol
  vpc_id      = each.value.vpc_id
  target_type = each.value.target_type

  health_check {
    path                = each.value.health_check_path
    interval            = each.value.health_check_interval
    timeout             = each.value.health_check_timeout
    healthy_threshold   = each.value.health_check_healthy_threshold
    unhealthy_threshold = each.value.health_check_unhealthy_threshold
    matcher             = each.value.health_check_matcher
  }

  tags = merge(
    {
      Name      = each.value.name
      ManagedBy = "Terraform"
    },
    each.value.tags
  )
}
 
# ============================================================
# Listeners
# ============================================================

resource "aws_lb_listener" "this" {
  for_each = {
    for listener in flatten([
      for lb_key, lb in var.load_balancers : [
        for listener_key, listener in lb.listeners : {
          key              = "${lb_key}-${listener_key}"
          lb_key           = lb_key
          listener_key     = listener_key
          port             = listener.port
          protocol         = listener.protocol
          default_tg_key   = "${lb_key}-${listener.default_target_group_key}"
        }
      ]
    ]) : listener.key => listener
  }

  load_balancer_arn = aws_lb.this[each.value.lb_key].arn
  port              = each.value.port
  protocol          = each.value.protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.value.default_tg_key].arn
  }
}

# ============================================================
# Listener Rules
# ============================================================

resource "aws_lb_listener_rule" "this" {
  for_each = {
    for rule in flatten([
      for lb_key, lb in var.load_balancers : [
        for listener_key, listener in lb.listeners : [
          for rule_key, rule in listener.rules : {
            key          = "${lb_key}-${listener_key}-${rule_key}"
            lb_key       = lb_key
            listener_key = listener_key
            rule_key     = rule_key
            priority     = rule.priority
            tg_key       = "${lb_key}-${rule.target_group_key}"
            path_patterns = rule.path_patterns
            host_headers  = rule.host_headers
            http_methods  = rule.http_methods
          }
        ]
      ]
    ]) : rule.key => rule
  }
 
  listener_arn = aws_lb_listener.this["${each.value.lb_key}-${each.value.listener_key}"].arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.value.tg_key].arn
  }

  dynamic "condition" {
    for_each = length(each.value.path_patterns) > 0 ? [1] : []
    content {
      path_pattern {
        values = each.value.path_patterns
      }
    }
  }

  dynamic "condition" {
    for_each = length(each.value.host_headers) > 0 ? [1] : []
    content {
      host_header {
        values = each.value.host_headers
      }
    }
  }

  dynamic "condition" {
    for_each = length(each.value.http_methods) > 0 ? [1] : []
    content {
      http_request_method {
        values = each.value.http_methods
      }
    }
  }
}