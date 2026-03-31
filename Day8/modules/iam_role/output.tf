# ============================================================
# Outputs for IAM Roles
# ============================================================

output "role_arns" {
  description = "ARNs of all IAM roles created by this module"
  value = {
    for role_key, role in aws_iam_role.this :
    role_key => role.arn
  }
}