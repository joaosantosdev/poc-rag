# Exemplo de uso dos módulos: fluxo de ingestão de documentos da POC de RAG
#
#   S3 (upload) ──EventBridge──▶ Rule ──▶ Step Function ──▶ Lambda ingest
#   API Gateway ──▶ Lambda authorizer

# ---------- S3 ----------

module "s3_poc_rag_documents" {
  source       = "../../modules/s3"
  project_name = var.project

  name                        = "poc-rag-documents-${local.account_id}"
  versioning                  = true
  abort_multipart_upload_days = 7
  noncurrent_expiration_days  = 30
  transitions = [
    { days = 30, storage_class = "STANDARD_IA" }
  ]

  eventbridge_enabled = true
}

# ---------- IAM ----------

module "iam" {
  source       = "../../modules/iam"
  project_name = var.project

  policies = {
    "lmb-poc-rag-authorizer" = { file = "iam-template/policy/policy-lmb-poc-rag-authorizer.json" }
    "lmb-poc-rag-ingest"     = { file = "iam-template/policy/policy-lmb-poc-rag-ingest.json" }
    "sfn-poc-rag-ingest"     = { file = "iam-template/policy/policy-sfn-poc-rag-ingest.json" }
    "evt-poc-rag-ingest"     = { file = "iam-template/policy/policy-evt-poc-rag-ingest.json" }
  }

  roles = {
    "lmb-poc-rag-authorizer" = {
      assume_policy_file = "iam-template/assume_policy/assume-lambda.json"
      policies           = ["lmb-poc-rag-authorizer"]
    }
    "lmb-poc-rag-ingest" = {
      assume_policy_file = "iam-template/assume_policy/assume-lambda.json"
      policies           = ["lmb-poc-rag-ingest"]
    }
    "sfn-poc-rag-ingest" = {
      assume_policy_file = "iam-template/assume_policy/assume-states.json"
      policies           = ["sfn-poc-rag-ingest"]
    }
    "evt-poc-rag-ingest" = {
      assume_policy_file = "iam-template/assume_policy/assume-events.json"
      policies           = ["evt-poc-rag-ingest"]
    }
  }

  template_vars = local.template_vars
}

# ---------- Lambdas ----------

module "lambda_poc_rag_ingest" {
  source       = "../../modules/lambda"
  project_name = var.project

  name       = "poc-rag-ingest"
  role_arn   = module.iam.role_arns["lmb-poc-rag-ingest"]
  source_dir = "${path.root}/src/ingest"
  handler    = "app.handler"
  publish    = true
  alias_name = "live"

  environment = {
    BUCKET_NAME = module.s3_poc_rag_documents.bucket_id
  }

  # Invocada pela Step Function (pela role da SFN): não precisa de resource policy
}

module "lambda_poc_rag_authorizer" {
  source       = "../../modules/lambda"
  project_name = var.project

  name       = "poc-rag-authorizer"
  role_arn   = module.iam.role_arns["lmb-poc-rag-authorizer"]
  source_dir = "${path.root}/src/authorizer"
  handler    = "app.handler"
  publish    = true
  alias_name = "live"

  # API Gateway invoca o authorizer: precisa de resource policy
  resource_policy_file = "lambda-template/resource_policy/policy-lmb-poc-rag-authorizer.json"
  template_vars        = local.template_vars

  # Exemplo com VPC e banco:
  # vpc = {
  #   subnet_ids         = ["subnet-xxx", "subnet-yyy"]
  #   security_group_ids = ["sg-xxx"]
  # }
  # database = {
  #   host       = "poc-rag.cluster-xxxx.us-east-1.rds.amazonaws.com"
  #   name       = "rag"
  #   username   = "app"
  #   secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:poc-rag-db-secret"
  # }
}

# ---------- Step Function ----------

module "sfn_poc_rag_ingest" {
  source       = "../../modules/step_function"
  project_name = var.project

  name            = "poc-rag-ingest"
  role_arn        = module.iam.role_arns["sfn-poc-rag-ingest"]
  definition_file = "sfn-template/definition/sfn-poc-rag-ingest.json"
  template_vars = {
    lambda_ingest_arn = module.lambda_poc_rag_ingest.alias_arn
  }

  publish    = true
  alias_name = "live"
}

# ---------- EventBridge ----------

module "evt_poc_rag_documents_created" {
  source       = "../../modules/event_bridge_rule"
  project_name = var.project

  name               = "poc-rag-documents-created"
  description        = "Upload de documento dispara a ingestão"
  event_pattern_file = "evt-template/pattern/evt-poc-rag-documents-created.json"
  template_vars = {
    bucket_name = module.s3_poc_rag_documents.bucket_id
  }

  targets = [
    {
      id       = "sfn-poc-rag-ingest"
      arn      = module.sfn_poc_rag_ingest.alias_arn
      role_arn = module.iam.role_arns["evt-poc-rag-ingest"]
      retry_policy = {
        maximum_retry_attempts = 3
      }
    }
  ]
}

# ---------- API Gateway ----------

module "apigw_poc_rag" {
  source       = "../../modules/api_gateway"
  project_name = var.project

  name                 = "poc-rag"
  type                 = "REST"
  description          = "API da POC de RAG (rotas publicadas pelo repositório da aplicação)"
  resource_policy_file = "apigw-template/resource_policy/policy-apigw-poc-rag.json"
  template_vars = {
    allowed_cidr = var.allowed_cidr
  }
}
