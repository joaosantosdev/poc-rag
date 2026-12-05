resource "aws_cognito_user_pool" "user_pool" {
  name                     = local.user_pool_name
  user_pool_tier           = var.tier
  deletion_protection      = var.deletion_protection
  username_attributes      = var.username_attributes
  auto_verified_attributes = var.auto_verified_attributes
  mfa_configuration        = var.mfa_configuration
  tags                     = merge(var.tags, local.default_tags)

  username_configuration {
    case_sensitive = var.case_sensitive_username
  }

  admin_create_user_config {
    allow_admin_create_user_only = var.admin_create_user_only
  }

  # Sem o bloco, o Cognito aplica a política padrão dele
  dynamic "password_policy" {
    for_each = var.password_policy_enabled ? [1] : []
    content {
      minimum_length                   = var.password_minimum_length
      require_lowercase                = var.password_require_lowercase
      require_uppercase                = var.password_require_uppercase
      require_numbers                  = var.password_require_numbers
      require_symbols                  = var.password_require_symbols
      temporary_password_validity_days = var.temporary_password_validity_days
    }
  }

  dynamic "software_token_mfa_configuration" {
    for_each = local.software_token_mfa_enabled ? [1] : []
    content {
      enabled = true
    }
  }

  # Recuperação de senha só por email verificado
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}
