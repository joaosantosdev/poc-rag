output "function_name" {
  description = "Nome da Lambda."
  value       = aws_lambda_function.lambda.function_name
}

output "function_arn" {
  description = "ARN da Lambda."
  value       = aws_lambda_function.lambda.arn
}

output "invoke_arn" {
  description = "Invoke ARN (para API Gateway)."
  value       = aws_lambda_function.lambda.invoke_arn
}

output "version" {
  description = "Versão publicada mais recente ($LATEST se publish = false)."
  value       = aws_lambda_function.lambda.version
}

output "alias_arn" {
  description = "ARN do alias (null se não houver). Use este ARN nos gatilhos."
  value       = try(aws_lambda_alias.alias[0].arn, null)
}

output "alias_invoke_arn" {
  description = "Invoke ARN do alias (para API Gateway)."
  value       = try(aws_lambda_alias.alias[0].invoke_arn, null)
}
