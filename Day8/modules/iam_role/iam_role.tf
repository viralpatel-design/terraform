# ============================================================
# IAM Roles for ECS
# ============================================================



resource "aws_iam_role" "this" {
  for_each           = var.iam_roles
  name               = each.value.name
  assume_role_policy = data.aws_iam_policy_document.trust[each.key].json

  tags = merge(
    {
      Name      = each.value.name
      ManagedBy = "Terraform"
    },
    lookup(each.value, "tags", {})
  )
}

# ---- Trust Policy (Assume Role Policy) ----
data "aws_iam_policy_document" "trust" {
  for_each = var.iam_roles

  dynamic "statement" {
    for_each = each.value.trust_policy_permissions
    content {
      sid     = statement.key
      actions = statement.value.actions

      dynamic "principals" {
        for_each = statement.value.principals
        content {
          type        = principals.value.type
          identifiers = principals.value.identifiers
        }
      }

      # ---- condition is fully optional ----
      dynamic "condition" {
        for_each = length(lookup(statement.value, "condition", [])) > 0 ? statement.value.condition : []
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

# ---- Attach Any Number of Policies to Each Role ----
resource "aws_iam_role_policy_attachment" "this" {
  for_each = {
    for item in flatten([
      for role_key, role in var.iam_roles : [
        for policy_key, policy_arn in lookup(role, "policies", {}) : {
          key        = "${role_key}-${policy_key}"
          role_name  = aws_iam_role.this[role_key].name
          policy_arn = policy_arn
        }
      ]
    ]) : item.key => item
  }

  role       = each.value.role_name
  policy_arn = each.value.policy_arn
}

















