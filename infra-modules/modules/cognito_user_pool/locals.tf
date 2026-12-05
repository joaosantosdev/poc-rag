locals {
  module_name    = "cognito_user_pool"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_id
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  cognito_prefix = "cognito-"
  user_pool_name = "${local.cognito_prefix}${var.name}"

  # MFA via app autenticador (TOTP) sempre que o MFA não estiver desligado
  software_token_mfa_enabled = var.mfa_configuration != "OFF"
}
