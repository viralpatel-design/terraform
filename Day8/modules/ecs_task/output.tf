################################################################################
# Outputs - output.tf
################################################################################

output "task_definition_arns" {
  description = "Map of task key => task definition ARN"
  value = {
    for k, td in aws_ecs_task_definition.ecs_tasks : k => td.arn
  }
}

output "task_definition_families" {
  description = "Map of task key => family name"
  value = {
    for k, td in aws_ecs_task_definition.ecs_tasks : k => td.family
  }
}

output "task_definition_revisions" {
  description = "Map of task key => revision number"
  value = {
    for k, td in aws_ecs_task_definition.ecs_tasks : k => td.revision
  }
}

output "log_group_names" {
  description = "Map of '<task_key>-<container_name>' => CloudWatch log group name"
  value = {
    for k, lg in aws_cloudwatch_log_group.ecs : k => lg.name
  }
}