locals {
  module_name    = "event_bridge_rule"
  module_version = "1.0.0"

  # Tags padrão: aplicadas por cima das tags informadas (não podem ser sobrescritas)
  default_tags = {
    Project       = var.project_name
    Module        = local.module_name
    ModuleVersion = local.module_version
  }

  rule_prefix = "evt-"
  rule_suffix = "-rule"
  rule_name   = "${local.rule_prefix}${var.name}${local.rule_suffix}"

  event_pattern = var.event_pattern_file != null ? templatefile(var.event_pattern_file, var.template_vars) : null

  # Alvos indexados pela posição (chaves estáveis no plan mesmo com ARN desconhecido)
  targets = { for i, t in var.targets : (t.id != null ? t.id : "target-${i}") => t }
}
