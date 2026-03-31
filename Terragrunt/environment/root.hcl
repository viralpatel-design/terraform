# environment/root.hcl

locals {
  path_parts  = split("/", path_relative_to_include())
  environment = local.path_parts[0]
  aws_region  = "ap-south-1"
  
  project     = "myapp"
}

# ─── BACKEND via remote_state (single source of truth) ───────────────────────
# This handles backend.tf generation automatically — do NOT also use generate "backend"

remote_state {
  backend = "s3"
  config = {
    bucket         = "terraform-state-info-remote-terragrunt"
    key            = "${local.path_parts[0]}/${local.path_parts[1]}/terraform.tfstate"
    region         = local.aws_region
    encrypt        = true
    use_lockfile = true
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# ─── PROVIDER (auto-generated) ───────────────────────────────────────────────

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Environment = "${local.environment}"
      Project     = "${local.project}"
      ManagedBy   = "Terraform"
    }
  }
}
EOF
}