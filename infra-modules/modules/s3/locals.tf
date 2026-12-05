locals {
  module_name    = "s3"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_name
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  s3_prefix   = "s3-"
  bucket_name = "${local.s3_prefix}${var.name}"

  # Policy informada (template com bucket_name/bucket_arn injetados) ou a padrão
  bucket_policy = var.policy_file != null ? templatefile(var.policy_file, merge(var.template_vars, {
    bucket_name = aws_s3_bucket.bucket.id
    bucket_arn  = aws_s3_bucket.bucket.arn
  })) : data.aws_iam_policy_document.default.json

  # Só cria a notificação se houver EventBridge ou algum destino SQS/SNS/Lambda
  notification_enabled = var.eventbridge_enabled || length(var.sqs_notifications) > 0 || length(var.sns_notifications) > 0 || length(var.lambda_notifications) > 0
}
