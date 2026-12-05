output "role_arns" {
  description = "ARN das roles, indexado pela chave de var.roles."
  value       = { for k, r in aws_iam_role.role : k => r.arn }
}

output "role_names" {
  description = "Nome das roles, indexado pela chave de var.roles."
  value       = { for k, r in aws_iam_role.role : k => r.name }
}

output "policy_arns" {
  description = "ARN das policies, indexado pela chave de var.policies."
  value       = { for k, p in aws_iam_policy.policy : k => p.arn }
}
