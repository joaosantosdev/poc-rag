locals {
  module_name    = "iam"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_name
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  policy_prefix = "policy-"
  role_prefix   = "role-"

  # Pares role x policy a anexar (chave "role/policy")
  role_policy_attachments = merge([
    for role_key, role in var.roles : {
      for policy_key in role.policies : "${role_key}/${policy_key}" => {
        role   = role_key
        policy = policy_key
      }
    }
  ]...)
}
