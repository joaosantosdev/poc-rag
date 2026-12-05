data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region

  # Nomes finais (prefixos aplicados pelos módulos). Montados aqui porque
  # templates que geram for_each precisam de valores conhecidos no plan.
  bucket_name    = "s3-poc-rag-documents-${local.account_id}"
  lambda_ingest  = "lmb-poc-rag-ingest"
  sfn_ingest     = "sfn-poc-rag-ingest"

  template_vars = {
    region     = local.region
    account_id = local.account_id
    bucket     = local.bucket_name
    db_cluster = var.db_cluster
    db_secret  = var.db_secret
  }
}
