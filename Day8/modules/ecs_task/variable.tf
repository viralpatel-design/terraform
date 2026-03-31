variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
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

    execution_role_arn = string
    task_role_arn      = string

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