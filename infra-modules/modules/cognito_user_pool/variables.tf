variable "project_id" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id não pode ser vazio."
  }
}

variable "name" {
  description = "Nome do user pool (recebe o prefixo cognito-)."
  type        = string
}

variable "tags" {
  description = "Tags do user pool."
  type        = map(string)
  default     = {}
}

variable "tier" {
  description = "Plano de recursos do user pool: LITE, ESSENTIALS ou PLUS."
  type        = string
  default     = "ESSENTIALS"

  validation {
    condition     = contains(["LITE", "ESSENTIALS", "PLUS"], var.tier)
    error_message = "tier deve ser LITE, ESSENTIALS ou PLUS."
  }
}

variable "deletion_protection" {
  description = "Impede que o user pool seja apagado (ACTIVE ou INACTIVE)."
  type        = string
  default     = "ACTIVE"

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.deletion_protection)
    error_message = "deletion_protection deve ser ACTIVE ou INACTIVE."
  }
}

variable "username_attributes" {
  description = "Atributos aceitos como login no lugar do username (email e/ou phone_number)."
  type        = list(string)
  default     = ["email"]
}

variable "auto_verified_attributes" {
  description = "Atributos verificados automaticamente no cadastro (email e/ou phone_number)."
  type        = list(string)
  default     = ["email"]
}

variable "case_sensitive_username" {
  description = "Diferencia maiúsculas de minúsculas no username."
  type        = bool
  default     = false
}

variable "admin_create_user_only" {
  description = "Só administradores criam usuários (desliga o auto cadastro)."
  type        = bool
  default     = true
}

variable "mfa_configuration" {
  description = "MFA: OFF, OPTIONAL ou ON. Quando ligado, usa app autenticador (TOTP)."
  type        = string
  default     = "OPTIONAL"

  validation {
    condition     = contains(["OFF", "OPTIONAL", "ON"], var.mfa_configuration)
    error_message = "mfa_configuration deve ser OFF, OPTIONAL ou ON."
  }
}

variable "password_policy_enabled" {
  description = "Aplica a política de senha definida pelas variáveis password_*. false = usa a política padrão do Cognito."
  type        = bool
  default     = true
}

variable "password_minimum_length" {
  description = "Tamanho mínimo da senha."
  type        = number
  default     = 12
}

variable "password_require_lowercase" {
  description = "Senha exige letra minúscula."
  type        = bool
  default     = true
}

variable "password_require_uppercase" {
  description = "Senha exige letra maiúscula."
  type        = bool
  default     = true
}

variable "password_require_numbers" {
  description = "Senha exige número."
  type        = bool
  default     = true
}

variable "password_require_symbols" {
  description = "Senha exige símbolo."
  type        = bool
  default     = true
}

variable "temporary_password_validity_days" {
  description = "Validade, em dias, da senha temporária criada pelo administrador."
  type        = number
  default     = 7
}
