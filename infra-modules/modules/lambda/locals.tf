locals {
  module_name    = "lambda"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_id
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  lambda_prefix = "lmb-"

  # Variáveis de conexão com o banco (a senha fica no Secrets Manager, nunca em texto puro)
  database_env = var.database == null ? {} : {
    DB_HOST       = var.database.host
    DB_PORT       = tostring(var.database.port)
    DB_NAME       = var.database.name
    DB_USER       = var.database.username
    DB_SECRET_ARN = var.database.secret_arn
  }

  env_vars = merge(local.database_env, var.environment)

  # Origem do código: source_dir (zipado aqui), filename (.zip pronto) ou s3_object
  zip_path = var.source_dir != null ? data.archive_file.code[0].output_path : var.filename
  zip_hash = (
    var.source_dir != null ? data.archive_file.code[0].output_base64sha256 :
    var.filename != null ? filebase64sha256(var.filename) :
    null
  )

  # Resource policy: aplica as template_vars e indexa os statements pelo Sid
  # Os dois lados do condicional são string (JSON): o jsondecode vem depois,
  # senão o Terraform reclama de tipos diferentes entre { Statement = [] } e o arquivo
  resource_policy = jsondecode(
    var.resource_policy_file == null ? jsonencode({ Statement = [] }) : templatefile(var.resource_policy_file, var.template_vars)
  )

  resource_policy_statements = {
    for st in local.resource_policy.Statement : st.Sid => {
      action         = try(tostring(st.Action), st.Action[0])
      principal      = try(st.Principal.Service, st.Principal.AWS)
      source_arn     = try(st.Condition.ArnLike["AWS:SourceArn"], st.Condition.ArnEquals["AWS:SourceArn"], null)
      source_account = try(st.Condition.StringEquals["AWS:SourceAccount"], null)
    }
  }
}
