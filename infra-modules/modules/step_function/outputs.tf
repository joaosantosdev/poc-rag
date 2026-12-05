output "state_machine_arn" {
  description = "ARN da state machine."
  value       = aws_sfn_state_machine.state_machine.arn
}

output "state_machine_name" {
  description = "Nome da state machine."
  value       = aws_sfn_state_machine.state_machine.name
}

output "version_arn" {
  description = "ARN da última versão publicada (null se publish = false)."
  value       = var.publish ? aws_sfn_state_machine.state_machine.state_machine_version_arn : null
}

output "alias_arn" {
  description = "ARN do alias (null se não houver). Use este ARN para iniciar execuções."
  value       = one(aws_sfn_alias.alias[*].arn)
}
