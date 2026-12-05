output "rule_arn" {
  description = "ARN da regra (use como AWS:SourceArn na policy dos alvos)."
  value       = aws_cloudwatch_event_rule.rule.arn
}

output "rule_name" {
  description = "Nome da regra."
  value       = aws_cloudwatch_event_rule.rule.name
}
