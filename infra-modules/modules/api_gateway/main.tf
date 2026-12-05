# Apenas o recurso da API. Rotas, integrações, deployment e stage
# são publicados pelo repositório da aplicação.

# ---------- REST (v1) ----------

resource "aws_api_gateway_rest_api" "rest" {
  count                        = var.type == "REST" ? 1 : 0
  name                         = local.api_name
  description                  = var.description
  disable_execute_api_endpoint = var.disable_execute_api_endpoint
  tags                         = merge(var.tags, local.default_tags)

  endpoint_configuration {
    types            = [var.endpoint_type]
    vpc_endpoint_ids = var.endpoint_type == "PRIVATE" ? var.vpc_endpoint_ids : null
  }
}

resource "aws_api_gateway_rest_api_policy" "policy" {
  count       = var.type == "REST" && var.resource_policy_file != null ? 1 : 0
  rest_api_id = aws_api_gateway_rest_api.rest[0].id
  policy      = templatefile(var.resource_policy_file, var.template_vars)
}

# ---------- HTTP (v2) ----------

resource "aws_apigatewayv2_api" "http" {
  count                        = var.type == "HTTP" ? 1 : 0
  name                         = local.api_name
  description                  = var.description
  protocol_type                = "HTTP"
  disable_execute_api_endpoint = var.disable_execute_api_endpoint
  tags                         = merge(var.tags, local.default_tags)

  dynamic "cors_configuration" {
    for_each = var.cors != null ? [var.cors] : []
    content {
      allow_origins     = cors_configuration.value.allow_origins
      allow_methods     = cors_configuration.value.allow_methods
      allow_headers     = cors_configuration.value.allow_headers
      expose_headers    = cors_configuration.value.expose_headers
      allow_credentials = cors_configuration.value.allow_credentials
      max_age           = cors_configuration.value.max_age
    }
  }

  lifecycle {
    precondition {
      condition     = var.resource_policy_file == null
      error_message = "HTTP API não suporta resource policy; use type = REST."
    }
  }
}
