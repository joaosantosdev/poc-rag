module "s3_poc_rag_documents" {
  source                      = "git::ssh://git@github.com/joaosantosdev/poc-rag.git//infra-modules/modules/s3?ref=main"
  name                        = "poc-rag-documents"
  eventbridge_enabled         = true
  project_id                  = var.project_id
  versioning                  = true
  abort_multipart_upload_days = 1
}


module "apigw_poc_rag" {
  source = "git::ssh://git@github.com/joaosantosdev/poc-rag.git//infra-modules/modules/api_gateway?ref=main"
  project_id                  = var.project_id
  type = ""
}