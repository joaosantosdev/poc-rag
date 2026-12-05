variable "project_name" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_name)) > 0
    error_message = "project_name não pode ser vazio."
  }
}

variable "name" {
  description = "Nome do bucket (recebe o prefixo s3-)."
  type        = string
}

variable "tags" {
  description = "Tags do bucket."
  type        = map(string)
  default     = {}
}

variable "policy_file" {
  description = "Caminho do template JSON da bucket policy. null = usa a policy padrão (nega acesso sem HTTPS)."
  type        = string
  default     = null
}

variable "template_vars" {
  description = "Variáveis do template da policy. bucket_name e bucket_arn são injetadas automaticamente."
  type        = map(string)
  default     = {}
}

variable "versioning" {
  description = "Habilita o versionamento do bucket."
  type        = bool
  default     = true
}

variable "transitions" {
  description = "Transições de storage class do lifecycle."
  type = list(object({
    days          = number
    storage_class = string
  }))
  default = []

  validation {
    condition = alltrue([
      for t in var.transitions : contains(
        ["STANDARD_IA", "ONEZONE_IA", "INTELLIGENT_TIERING", "GLACIER_IR", "GLACIER", "DEEP_ARCHIVE"],
        t.storage_class
      )
    ])
    error_message = "storage_class deve ser STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER_IR, GLACIER ou DEEP_ARCHIVE."
  }
}

variable "expiration_days" {
  description = "Dias até expirar os objetos atuais. null = não expira."
  type        = number
  default     = null
}

variable "noncurrent_expiration_days" {
  description = "Dias até expirar versões não correntes. null = não expira."
  type        = number
  default     = null
}

variable "abort_multipart_upload_days" {
  description = "Dias até abortar multipart uploads incompletos. null = não aborta."
  type        = number
  default     = null
}

variable "eventbridge_enabled" {
  description = "Ativa o envio dos eventos do bucket para o EventBridge (as regras ficam em outro módulo)."
  type        = bool
  default     = false
}

variable "sqs_notifications" {
  description = "Notificações diretas do S3 para filas SQS."
  type = list(object({
    arn           = string
    events        = optional(list(string), ["s3:ObjectCreated:*"])
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = []
}

variable "sns_notifications" {
  description = "Notificações diretas do S3 para tópicos SNS."
  type = list(object({
    arn           = string
    events        = optional(list(string), ["s3:ObjectCreated:*"])
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = []
}

variable "lambda_notifications" {
  description = "Notificações diretas do S3 para Lambdas (a permissão de invocação fica no módulo da Lambda)."
  type = list(object({
    arn           = string
    events        = optional(list(string), ["s3:ObjectCreated:*"])
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = []
}
