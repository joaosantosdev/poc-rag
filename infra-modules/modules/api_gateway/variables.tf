variable "project_id" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id não pode ser vazio."
  }
}

variable "name" {
  description = "Nome da API (recebe o prefixo apigw-)."
  type        = string
}

variable "type" {
  description = "Tipo da API: REST (API Gateway v1) ou HTTP (API Gateway v2)."
  type        = string

  validation {
    condition     = contains(["REST", "HTTP"], var.type)
    error_message = "type deve ser REST ou HTTP."
  }
}

variable "description" {
  description = "Descrição da API."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags da API."
  type        = map(string)
  default     = {}
}

variable "disable_execute_api_endpoint" {
  description = "Desabilita o endpoint padrão execute-api (use quando houver domínio customizado)."
  type        = bool
  default     = false
}

# ---------- Apenas REST ----------

variable "endpoint_type" {
  description = "REST: tipo de endpoint (REGIONAL, EDGE ou PRIVATE)."
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "EDGE", "PRIVATE"], var.endpoint_type)
    error_message = "endpoint_type deve ser REGIONAL, EDGE ou PRIVATE."
  }
}

variable "vpc_endpoint_ids" {
  description = "REST PRIVATE: IDs dos VPC endpoints (execute-api) com acesso à API."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.vpc_endpoint_ids) == 0 || (var.type == "REST" && var.endpoint_type == "PRIVATE")
    error_message = "vpc_endpoint_ids só é usado com type = REST e endpoint_type = PRIVATE."
  }

  validation {
    condition     = var.type != "REST" || var.endpoint_type != "PRIVATE" || length(var.vpc_endpoint_ids) > 0
    error_message = "endpoint_type = PRIVATE exige ao menos um vpc_endpoint_id."
  }

  validation {
    condition     = alltrue([for id in var.vpc_endpoint_ids : can(regex("^vpce-[0-9a-f]+$", id))])
    error_message = "Cada vpc_endpoint_id deve estar no formato vpce-xxxxxxxx."
  }
}

variable "resource_policy_file" {
  description = "REST: caminho do template JSON da resource policy. null = sem policy."
  type        = string
  default     = null
}

variable "template_vars" {
  description = "Variáveis aplicadas no template da resource policy."
  type        = map(string)
  default     = {}
}

# ---------- Apenas HTTP ----------

variable "cors" {
  description = "HTTP: configuração de CORS. null = sem CORS."
  type = object({
    allow_origins     = list(string)
    allow_methods     = optional(list(string), ["*"])
    allow_headers     = optional(list(string), ["*"])
    expose_headers    = optional(list(string), [])
    allow_credentials = optional(bool, false)
    max_age           = optional(number, 0)
  })
  default = null

  validation {
    condition     = var.cors == null || var.type == "HTTP"
    error_message = "cors só é suportado em type = HTTP. Em REST, o CORS é configurado nas rotas pelo repositório de publicação."
  }
}
