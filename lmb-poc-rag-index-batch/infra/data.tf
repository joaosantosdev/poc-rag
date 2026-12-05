data "aws_region" "aws_region" {}

# API criada no general-resources (módulo api_gateway aplica o prefixo apigw-)
data "aws_api_gateway_rest_api" "apigw_poc_rag" {
  name = "apigw-poc-rag"
}
