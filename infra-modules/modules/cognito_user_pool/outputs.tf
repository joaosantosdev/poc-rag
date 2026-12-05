output "user_pool_id" {
  description = "ID do user pool (ex.: us-east-1_AbCdEfGhI)."
  value       = aws_cognito_user_pool.user_pool.id
}

output "user_pool_arn" {
  description = "ARN do user pool (use no Resource de policies IAM)."
  value       = aws_cognito_user_pool.user_pool.arn
}

output "user_pool_name" {
  description = "Nome final do user pool (com prefixo)."
  value       = aws_cognito_user_pool.user_pool.name
}

output "endpoint" {
  description = "Endpoint do user pool (issuer do JWT: https://<endpoint>)."
  value       = aws_cognito_user_pool.user_pool.endpoint
}
