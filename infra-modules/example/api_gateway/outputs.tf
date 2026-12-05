output "rest_api_id" {
  value = module.apigw_rest_example.api_id
}

output "rest_root_resource_id" {
  value = module.apigw_rest_example.root_resource_id
}

output "rest_execution_arn" {
  value = module.apigw_rest_example.execution_arn
}

output "http_api_id" {
  value = module.apigw_http_example.api_id
}

output "http_api_endpoint" {
  value = module.apigw_http_example.api_endpoint
}
