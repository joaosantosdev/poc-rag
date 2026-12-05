locals {
  module_name    = "api_gateway"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_name
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  apigw_prefix = "apigw-"
  api_name     = "${local.apigw_prefix}${var.name}"
}
