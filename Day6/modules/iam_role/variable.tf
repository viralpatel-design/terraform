
# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
}

