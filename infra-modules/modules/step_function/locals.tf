locals {
  module_name    = "step_function"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_name
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  sfn_prefix = "sfn-"
  sfn_name   = "${local.sfn_prefix}${var.name}"

  # Roteamento do alias: versões informadas ou 100% na última versão publicada
  alias_routing = length(var.alias_routing) > 0 ? [
    for r in var.alias_routing : {
      version_arn = "${aws_sfn_state_machine.state_machine.arn}:${r.version}"
      weight      = r.weight
    }
  ] : [
    {
      version_arn = aws_sfn_state_machine.state_machine.state_machine_version_arn
      weight      = 100
    }
  ]
}
