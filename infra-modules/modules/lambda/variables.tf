variable "project_name" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_name)) > 0
    error_message = "project_name não pode ser vazio."
  }
}

variable "name" {
  description = "Nome da Lambda (recebe o prefixo lmb-)."
  type        = string
}

variable "role_arn" {
  description = "ARN da role de execução da Lambda."
  type        = string
}

variable "source_dir" {
  description = "Pasta com o código; o Terraform gera o .zip. Use apenas uma origem: source_dir, filename ou s3_object."
  type        = string
  default     = null

  validation {
    condition     = length(compact([var.source_dir, var.filename, try(var.s3_object.key, null)])) == 1
    error_message = "Informe exatamente uma origem de código: source_dir, filename ou s3_object."
  }
}

variable "filename" {
  description = "Caminho de um .zip já pronto com o código da Lambda."
  type        = string
  default     = null
}

variable "s3_object" {
  description = "Pacote já publicado no S3 (ex.: pelo CI)."
  type = object({
    bucket  = string
    key     = string
    version = optional(string)
  })
  default = null
}

variable "publish" {
  description = "Publica uma nova versão imutável a cada mudança de código/configuração."
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Alias apontando para a última versão publicada (ex.: live). Requer publish = true."
  type        = string
  default     = null
}

variable "handler" {
  description = "Handler da função (ex.: app.handler)."
  type        = string
}

variable "runtime" {
  description = "Runtime da Lambda."
  type        = string
  default     = "python3.12"
}

variable "memory_size" {
  description = "Memória em MB."
  type        = number
  default     = 256
}

variable "timeout" {
  description = "Timeout em segundos."
  type        = number
  default     = 30
}

variable "environment" {
  description = "Variáveis de ambiente adicionais."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags da Lambda."
  type        = map(string)
  default     = {}
}

variable "vpc" {
  description = "Configuração de VPC. null = Lambda fora da VPC."
  type = object({
    subnet_ids         = list(string)
    security_group_ids = list(string)
  })
  default = null
}

variable "database" {
  description = "Conexão com o banco, exposta como variáveis de ambiente DB_*. null = sem banco."
  type = object({
    host       = string
    port       = optional(number, 5432)
    name       = string
    username   = string
    secret_arn = string
  })
  default = null
}

variable "resource_policy_file" {
  description = "Caminho do template JSON da resource policy da Lambda (quem pode invocá-la). null = nenhuma."
  type        = string
  default     = null
}

variable "template_vars" {
  description = "Variáveis aplicadas no template da resource policy."
  type        = map(string)
  default     = {}
}
