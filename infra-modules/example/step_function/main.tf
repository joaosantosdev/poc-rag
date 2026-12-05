# Exemplo: state machine a partir de template, com versões publicadas e alias

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region
}

module "iam" {
  source       = "../../modules/iam"
  project_name = "poc-rag"

  policies = {
    "sfn-example-flow" = { file = "iam-template/policy/policy-sfn-example-flow.json" }
  }
  roles = {
    "sfn-example-flow" = {
      assume_policy_file = "iam-template/assume_policy/assume-states.json"
      policies           = ["sfn-example-flow"]
    }
  }
  template_vars = {
    region     = local.region
    account_id = local.account_id
  }
}

module "sfn_example" {
  source       = "../../modules/step_function"
  project_name = "poc-rag"

  name            = "example-flow"
  role_arn        = module.iam.role_arns["sfn-example-flow"]
  type            = "STANDARD"
  definition_file = "sfn-template/definition/sfn-example-flow.json"
  template_vars = {
    wait_seconds = "5"
  }

  publish    = true
  alias_name = "live"

  # Canary entre duas versões já publicadas:
  # alias_routing = [
  #   { version = 1, weight = 90 },
  #   { version = 2, weight = 10 }
  # ]

  # Logs de execução (o log group precisa existir e a role precisa de logs:*Delivery*):
  # log_group_arn = aws_cloudwatch_log_group.sfn.arn
  # log_level     = "ERROR"

  tracing_enabled = false
  tags            = { Owner = "time-rag" }
}
