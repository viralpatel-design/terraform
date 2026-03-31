resource "aws_cloudwatch_log_group" "ecs" {
  for_each = var.ecs_tasks

  name              = "/ecs/${each.value.family}-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = {
    Name        = "${each.value.family}-${var.environment}-logs"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_ecs_task_definition" "ecs_tasks" {

  for_each = var.ecs_tasks

  family                   = each.value.family
  network_mode             = each.value.network_mode
  requires_compatibilities = [each.value.launch_type]

  cpu    = each.value.cpu
  memory = each.value.memory

  execution_role_arn = each.value.execution_role_arn
  task_role_arn      = each.value.task_role_arn

  container_definitions = jsonencode([
    for container in each.value.containers : {

      name      = container.name
      image     = container.image
      essential = container.essential

      portMappings = [
        for port in lookup(container, "port_mappings", []) : {
          containerPort = port.container_port
          protocol      = port.protocol
        }
      ]

      dependsOn = lookup(container, "depends_on", null)

      environment = [
        for env in lookup(container, "environment", []) : {
          name  = env.name
          value = env.value
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs[each.key].name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = container.name
        }
      }

      healthCheck = lookup(container, "health_check", null)
    }
  ])

  tags = merge(
    {
      Name        = "${each.value.family}-${var.environment}"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    each.value.tags
  )

  depends_on = [
    aws_cloudwatch_log_group.ecs
  ]
}