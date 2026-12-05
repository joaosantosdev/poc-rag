locals {
  lambda_dir = "${path.module}/../lambda"

  template_vars = {
    region               = data.aws_region.current.region
    account_id           = data.aws_caller_identity.current.account_id
    cognito_user_pool_id = one(data.aws_cognito_user_pools.cognito_poc_rag_users.ids)
    apigw_execution_arn  = data.aws_api_gateway_rest_api.apigw_poc_rag.execution_arn
  }
}
