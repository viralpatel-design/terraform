
# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
variable "iam_roles" {
  description = "Map of IAM role definitions — supports multiple roles, optional conditions, any number of policies"
  type = map(object({

    # ---- Role Name ----
    name = string

    # ---- Trust Policy ----
    trust_policy_permissions = map(object({
      actions = list(string)
      principals = list(object({
        type        = string
        identifiers = list(string)
      }))
      # condition is fully optional — omit it or pass empty list []
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))

    # ---- Policies — add any number of policies ----
    # key = friendly name, value = policy ARN
    policies = optional(map(string), {})

    # ---- Tags are optional ----
    tags = optional(map(string), {})
  }))
  default = {}
}
