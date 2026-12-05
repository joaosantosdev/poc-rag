output "bucket_id" {
  value = module.s3_poc_rag_documents.bucket_id
}

output "lambda_ingest_alias_arn" {
  value = module.lambda_poc_rag_ingest.alias_arn
}

output "lambda_authorizer_alias_arn" {
  value = module.lambda_poc_rag_authorizer.alias_arn
}

output "sfn_ingest_alias_arn" {
  value = module.sfn_poc_rag_ingest.alias_arn
}

output "evt_rule_arn" {
  value = module.evt_poc_rag_documents_created.rule_arn
}

output "api_id" {
  value = module.apigw_poc_rag.api_id
}

output "api_root_resource_id" {
  value = module.apigw_poc_rag.root_resource_id
}
