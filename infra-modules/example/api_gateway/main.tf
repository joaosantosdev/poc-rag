# Exemplo: uma REST API (com resource policy) e uma HTTP API (com CORS).
# Só o recurso da API: rotas, deployment e stage são do repositório de publicação.

module "apigw_rest_example" {
  source       = "../../modules/api_gateway"
  project_name = "poc-rag"

  name          = "example-rest"
  type          = "REST"
  description   = "REST API de exemplo"
  endpoint_type = "REGIONAL"

  resource_policy_file = "apigw-template/resource_policy/policy-apigw-example-rest.json"
  template_vars = {
    allowed_cidr = "0.0.0.0/0"
  }

  # API privada (acesso só pela VPC):
  # endpoint_type    = "PRIVATE"
  # vpc_endpoint_ids = ["vpce-0123456789abcdef0"]

  tags = { Owner = "time-rag" }
}

module "apigw_http_example" {
  source       = "../../modules/api_gateway"
  project_name = "poc-rag"

  name        = "example-http"
  type        = "HTTP"
  description = "HTTP API de exemplo"

  cors = {
    allow_origins = ["https://app.example.com"]
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["content-type", "authorization"]
    max_age       = 300
  }

  tags = { Owner = "time-rag" }
}
