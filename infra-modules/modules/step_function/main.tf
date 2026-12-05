resource "aws_sfn_state_machine" "state_machine" {
  name       = local.sfn_name
  role_arn   = var.role_arn
  type       = var.type
  definition = templatefile(var.definition_file, var.template_vars)
  publish    = var.publish
  tags       = merge(var.tags, local.default_tags)

  dynamic "logging_configuration" {
    for_each = var.log_group_arn != null ? [var.log_group_arn] : []
    content {
      log_destination        = "${logging_configuration.value}:*"
      level                  = var.log_level
      include_execution_data = var.log_include_execution_data
    }
  }

  tracing_configuration {
    enabled = var.tracing_enabled
  }
}

resource "aws_sfn_alias" "alias" {
  count = var.alias_name != null ? 1 : 0
  name  = var.alias_name

  dynamic "routing_configuration" {
    for_each = local.alias_routing
    content {
      state_machine_version_arn = routing_configuration.value.version_arn
      weight                    = routing_configuration.value.weight
    }
  }
}
