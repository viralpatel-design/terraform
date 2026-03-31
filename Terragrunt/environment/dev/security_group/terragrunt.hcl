# environment/dev/security_group/terragrunt.hcl

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../modules/security_group"
}

# Pull VPC outputs without hardcoding the VPC ID
dependency "vpc" {
  config_path = "../vpc"

  # Fallback values so plan works before vpc is applied
  mock_outputs = {
    vpc_id = "vpc-00000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  vpc_id      = dependency.vpc.outputs.vpc_id
  environment = "dev"
}