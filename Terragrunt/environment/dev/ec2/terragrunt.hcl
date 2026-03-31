# environment/dev/ec2/terragrunt.hcl

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../modules/ec2"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    public_subnet_ids = ["subnet-00000000"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "security_group" {
  config_path = "../security_group"
  mock_outputs = {
    instance_sg_id = "sg-00000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  ami           = "ami-0c02fb55956c7d316"   # Amazon Linux 2
  instance_type = "t3.micro"
  subnet_id     = dependency.vpc.outputs.public_subnet_ids[0]
  sg_ids        = [dependency.security_group.outputs.instance_sg_id]
  environment   = "dev"
}