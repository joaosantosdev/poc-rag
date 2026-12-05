variable "project" {
  description = "Nome do projeto."
  type        = string
  default     = "poc-rag"
}

variable "environment" {
  description = "Nome do ambiente."
  type        = string
}

variable "aws_region" {
  description = "Região AWS."
  type        = string
  default     = "us-east-1"
}

variable "allowed_cidr" {
  description = "CIDR com acesso à API (resource policy do API Gateway)."
  type        = string
}

variable "db_cluster" {
  description = "Nome do cluster Aurora (RDS Data API) usado pelo authorizer."
  type        = string
}

variable "db_secret" {
  description = "Nome do secret do banco no Secrets Manager."
  type        = string
}
