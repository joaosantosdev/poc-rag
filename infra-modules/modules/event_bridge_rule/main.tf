resource "aws_cloudwatch_event_rule" "rule" {
  name                = local.rule_name
  description         = var.description
  event_bus_name      = var.event_bus_name
  event_pattern       = local.event_pattern
  schedule_expression = var.schedule_expression
  state               = var.state
  tags                = merge(var.tags, local.default_tags)
}

# As permissões de cada alvo (resource policy da Lambda, policy da fila/tópico)
# ficam no módulo do próprio alvo.
resource "aws_cloudwatch_event_target" "target" {
  for_each       = local.targets
  rule           = aws_cloudwatch_event_rule.rule.name
  event_bus_name = var.event_bus_name
  target_id      = each.key
  arn            = each.value.arn
  role_arn       = each.value.role_arn
  input          = each.value.input
  input_path     = each.value.input_path

  dynamic "input_transformer" {
    for_each = each.value.input_transformer != null ? [each.value.input_transformer] : []
    content {
      input_paths    = input_transformer.value.input_paths
      input_template = input_transformer.value.input_template
    }
  }

  dynamic "sqs_target" {
    for_each = each.value.message_group_id != null ? [each.value.message_group_id] : []
    content {
      message_group_id = sqs_target.value
    }
  }

  dynamic "dead_letter_config" {
    for_each = each.value.dead_letter_arn != null ? [each.value.dead_letter_arn] : []
    content {
      arn = dead_letter_config.value
    }
  }

  dynamic "retry_policy" {
    for_each = each.value.retry_policy != null ? [each.value.retry_policy] : []
    content {
      maximum_event_age_in_seconds = retry_policy.value.maximum_event_age_in_seconds
      maximum_retry_attempts       = retry_policy.value.maximum_retry_attempts
    }
  }
}
