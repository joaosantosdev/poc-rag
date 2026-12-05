output "api_id" {
  description = "ID da API (usado pelo repositório de publicação)."
  value       = one(concat(aws_api_gateway_rest_api.rest[*].id, aws_apigatewayv2_api.http[*].id))
}

output "api_arn" {
  description = "ARN da API."
  value       = one(concat(aws_api_gateway_rest_api.rest[*].arn, aws_apigatewayv2_api.http[*].arn))
}

output "execution_arn" {
  description = "Execution ARN (use como AWS:SourceArn na resource policy da Lambda, ex.: <execution_arn>/*)."
  value       = one(concat(aws_api_gateway_rest_api.rest[*].execution_arn, aws_apigatewayv2_api.http[*].execution_arn))
}

output "root_resource_id" {
  description = "REST: ID do resource raiz \"/\" (null para HTTP)."
  value       = one(aws_api_gateway_rest_api.rest[*].root_resource_id)
}

output "api_endpoint" {
  description = "HTTP: endpoint padrão da API (null para REST; o endpoint REST depende do stage)."
  value       = one(aws_apigatewayv2_api.http[*].api_endpoint)
}
