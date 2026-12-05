data "aws_region" "aws_region" {}

# API criada no general-resources (módulo api_gateway aplica o prefixo apigw-)
data "aws_api_gateway_rest_api" "apigw_poc_rag" {
  name = "apigw-poc-rag"
}

# User pool criado no general-resources (módulo cognito_user_pool aplica o prefixo cognito-)
data "aws_cognito_user_pools" "cognito_poc_rag_users" {
  name = "cognito-poc-rag-users"
}
