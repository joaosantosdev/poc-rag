locals {
  lambda_dir = "${path.module}/../lambda"

  template_vars = {
    region              = data.aws_region.current.region
    account_id          = data.aws_caller_identity.current.account_id
    bucket_name         = "s3-poc-rag-documents" # bucket criado no general-resources (prefixo s3-)
    apigw_execution_arn = data.aws_api_gateway_rest_api.apigw_poc_rag.execution_arn
  }
}
