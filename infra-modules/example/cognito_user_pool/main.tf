# Exemplo: user pool do Cognito no plano ESSENTIALS (padrão do módulo)

module "cognito_user_pool_example" {
  source     = "../../modules/cognito_user_pool"
  project_id = "poc-rag"

  name = "example-users"
  tags = { Owner = "time-rag" }

  # tier = "LITE"                  # padrão: ESSENTIALS
  deletion_protection = "INACTIVE" # exemplo: permite destroy
  mfa_configuration   = "OPTIONAL"
}
