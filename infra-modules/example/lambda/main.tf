# Exemplo: Lambda com código de uma pasta, versão publicada + alias e resource policy

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region
}

# Role de execução
module "iam" {
  source       = "../../modules/iam"
  project_name = "poc-rag"

  policies = {
    "lmb-example-hello" = { file = "iam-template/policy/policy-lmb-example-hello.json" }
  }
  roles = {
    "lmb-example-hello" = {
      assume_policy_file = "iam-template/assume_policy/assume-lambda.json"
      policies           = ["lmb-example-hello"]
    }
  }
  template_vars = {
    region     = local.region
    account_id = local.account_id
  }
}

module "lambda_example" {
  source       = "../../modules/lambda"
  project_name = "poc-rag"

  name     = "example-hello"
  role_arn = module.iam.role_arns["lmb-example-hello"]

  # Origem do código (use só uma): source_dir, filename ou s3_object
  source_dir = "${path.root}/src/hello"
  # filename  = "dist/hello.zip"
  # s3_object = { bucket = "meu-bucket-de-artefatos", key = "hello/1.0.0.zip" }

  handler     = "app.handler"
  runtime     = "python3.12"
  memory_size = 128
  timeout     = 10

  # Versão imutável a cada mudança + alias apontando para a última
  publish    = true
  alias_name = "live"

  environment = {
    LOG_LEVEL = "INFO"
  }

  # Quem pode invocar a Lambda (cada Statement vira um aws_lambda_permission no alias)
  resource_policy_file = "lambda-template/resource_policy/policy-lmb-example-hello.json"
  template_vars = {
    bucket_arn = "arn:aws:s3:::s3-example-documents-${local.account_id}"
    account_id = local.account_id
  }

  # VPC e banco (opcionais):
  # vpc = {
  #   subnet_ids         = ["subnet-xxx", "subnet-yyy"]
  #   security_group_ids = ["sg-xxx"]
  # }
  # database = {
  #   host       = "example.cluster-xxxx.us-east-1.rds.amazonaws.com"
  #   name       = "rag"
  #   username   = "app"
  #   secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:example-db"
  # }

  tags = { Owner = "time-rag" }
}
