# Exemplo: policies gerenciadas + roles com as policies anexadas

module "iam" {
  source       = "../../modules/iam"
  project_name = "poc-rag"

  policies = {
    "lmb-example-reader" = { file = "iam-template/policy/policy-lmb-example-reader.json" }
  }

  roles = {
    "lmb-example-reader" = {
      assume_policy_file = "iam-template/assume_policy/assume-lambda.json"
      policies           = ["lmb-example-reader"]
      tags               = { Owner = "time-rag" }
    }
  }

  template_vars = {
    region     = data.aws_region.current.region
    account_id = data.aws_caller_identity.current.account_id
    bucket     = "s3-example-${data.aws_caller_identity.current.account_id}"
  }
}
