# ============================================================
# Dev Environment — main.tf
# Wires all modules together.
# Outputs from one module are passed directly into the next —
# no value is repeated or hardcoded.
# ============================================================

# ---------------------------------------------------------------
# 1. VPC
#    Outputs: vpc_id, public_subnet_ids, private_subnet_ids
# ---------------------------------------------------------------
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
module "security_groups" {
  source = "../../modules/security_groups"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
}

# ---------------------------------------------------------------
# 3. IAM Roles
#    Outputs: execution_role_arn, task_role_arn
# ---------------------------------------------------------------
module "iam_role" {
  source = "../../modules/iam_role"

  project_name = var.project_name
  environment  = var.environment
}

# ---------------------------------------------------------------
# 4. CloudWatch Log Group
#    Outputs: log_group_name
# ---------------------------------------------------------------
module "cloud_watch" {
  source = "../../modules/cloud_watch"

  project_name       = var.project_name
  environment        = var.environment
  log_retention_days = var.log_retention_days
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

module "ecs_task" {
  source = "../../modules/ecs_task" # Adjust the path to the ecs_task module as necessary

  # Project-related variables
  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  # Backend container settings
  backend_container_name   = var.backend_container_name
  backend_container_port   = var.backend_container_port
  backend_image            = var.backend_image
  backend_health_check_url = var.backend_health_check_url

  # Frontend container settings
  frontend_container_name   = var.frontend_container_name
  frontend_container_port   = var.frontend_container_port
  frontend_image            = var.frontend_image
  ecs_execution_role_arn    = module .iam_role.execution_role_arn
  ecs_task_role_arn         = module.iam_role.task_role_arn
  cloudwatch_log_group_name = module.cloud_watch.cloudwatch_log_ecs
  task_cpu = var.task_cpu
  task_memory = var.task_memory
}

# ---------------------------------------------------------------
# 7. Load Balancer
#    Inputs:  vpc_id, public_subnet_ids ← vpc module
#             alb_sg_id                 ← security_groups module
#    Outputs: target_group_arn, http_listener_arn, alb_dns_name
# ---------------------------------------------------------------
module "load_balancer" {
  source = "../../modules/load_balancer"

  project_name            = var.project_name
  environment             = var.environment
  vpc_id                  = module.vpc.vpc_id
  public_subnet_ids       = module.vpc.public_subnet_ids
  frontend_container_port = var.frontend_container_port
  alb_sg_id               = [module.security_groups.alb_security_group_id]
  health_check_path       = var.health_check_path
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
module "ecs_service" {
  source = "../../modules/ecs_service"

  project_name        = var.project_name
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  desired_count       = var.desired_count
  ecs_cluster_id      = module.ecs_cluster.ecs_cluster_id
  task_definition_arn = module.ecs_task.ecs_task_definition_arn

  # Network — from vpc + security_groups modules
  private_subnet_ids        = module.vpc.private_subnet_ids
  frontend_container_name   = var.frontend_container_name
  frontend_container_port   = var.frontend_container_port
  ecs_security_group_ids    = [module.security_groups.ecs_security_group_id]
  frontend_target_group_arn = module.load_balancer.frontend_target_group_arn
  http_listener_arn         = module.load_balancer.http_listener_arn

  depends_on = [module.load_balancer]

}

# ---------------------------------------------------------------
# 9. Auto Scaling
#    Inputs:  cluster_name ← ecs_cluster module
#             service_name ← ecs_service module
# ---------------------------------------------------------------
module "auto_scaling" {
  source = "../../modules/auto_scaling"

  project_name     = var.project_name
  environment      = var.environment
  resource_id      = "service/${module.ecs_cluster.cluster_name}/${module.ecs_service.service_name}"
  asg_min_capacity = var.asg_min_capacity
  asg_max_capacity = var.asg_max_capacity
  ecs_cluster_name = module.ecs_cluster.cluster_name
  ecs_service_name = module.ecs_service.service_name

  depends_on = [module.ecs_service]
}
