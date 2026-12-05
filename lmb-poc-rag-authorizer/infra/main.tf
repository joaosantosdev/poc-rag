module "iam" {
  source     = "git::ssh://git@github.com/joaosantosdev/poc-rag.git//infra-modules/modules/iam?ref=main"
  project_id = var.project_id

  policies = {
    "poc-rag-authorizer" = { file = "iam-template/policy-lmb-poc-rag-authorizer.json" }
  }

  roles = {
    "lmb-poc-rag-authorizer" = {
      assume_policy_file = "iam-template/assume-lambda.json"
      policies           = ["poc-rag-authorizer"]
    }
  }

  template_vars = local.template_vars
}

module "lmb_poc_rag_authorizer" {
  source               = "git::ssh://git@github.com/joaosantosdev/poc-rag.git//infra-modules/modules/lambda?ref=main"
  project_id           = var.project_id
  name                 = "poc-rag-authorizer"
  role_arn             = module.iam.role_arns["lmb-poc-rag-authorizer"]
  source_dir           = "${local.lambda_dir}/dist"
  handler              = "index.handler"
  runtime              = "nodejs22.x"
  resource_policy_file = "iam-template/resource-policy-lmb-poc-rag-authorizer.json"
  template_vars        = local.template_vars

  # Build antes do zip: com mudança no build, o archive_file é lido só no apply
  depends_on = [terraform_data.lmb_poc_rag_authorizer_build]
}
