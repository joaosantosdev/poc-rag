# Zipa a pasta do código quando source_dir é informado
data "archive_file" "code" {
  count       = var.source_dir != null ? 1 : 0
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.root}/.build/${local.lambda_prefix}${var.name}.zip"
}

resource "aws_lambda_function" "lambda" {
  function_name     = "${local.lambda_prefix}${var.name}"
  role              = var.role_arn
  filename          = local.zip_path
  s3_bucket         = try(var.s3_object.bucket, null)
  s3_key            = try(var.s3_object.key, null)
  s3_object_version = try(var.s3_object.version, null)
  source_code_hash  = local.zip_hash
  publish           = var.publish
  handler           = var.handler
  runtime           = var.runtime
  memory_size       = var.memory_size
  timeout           = var.timeout
  tags              = merge(var.tags, local.default_tags)

  dynamic "environment" {
    for_each = length(local.env_vars) > 0 ? [local.env_vars] : []
    content {
      variables = environment.value
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc != null ? [var.vpc] : []
    content {
      subnet_ids         = var.vpc.subnet_ids
      security_group_ids = var.vpc.security_group_ids
    }
  }
}

# Alias aponta sempre para a última versão publicada
resource "aws_lambda_alias" "alias" {
  count            = var.publish && var.alias_name != null ? 1 : 0
  name             = var.alias_name
  function_name    = aws_lambda_function.lambda.function_name
  function_version = aws_lambda_function.lambda.version
}

# Resource policy da Lambda: arquivo + template_vars.
# A AWS não aceita o documento inteiro, então cada Statement vira uma permissão.
# Se houver alias, a permissão vai no alias, que é o ARN usado pelos gatilhos.
resource "aws_lambda_permission" "resource_policy" {
  for_each       = local.resource_policy_statements
  statement_id   = each.key
  action         = each.value.action
  function_name  = aws_lambda_functppion.lambda.function_name
  qualifier      = try(aws_lambda_alias.alias[0].name, null)
  principal      = each.value.principal
  source_arn     = each.value.source_arn
  source_account = each.value.source_account
}
