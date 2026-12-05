variable "project_name" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_name)) > 0
    error_message = "project_name não pode ser vazio."
  }
}

variable "name" {
  description = "Nome da state machine (recebe o prefixo sfn-)."
  type        = string
}

variable "role_arn" {
  description = "ARN da role de execução da state machine."
  type        = string
}

variable "definition_file" {
  description = "Caminho do template JSON (ASL) da state machine."
  type        = string
}

variable "template_vars" {
  description = "Variáveis aplicadas no template da definição (ex.: ARNs das Lambdas)."
  type        = map(string)
  default     = {}
}

variable "type" {
  description = "Tipo da state machine: STANDARD ou EXPRESS."
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "EXPRESS"], var.type)
    error_message = "type deve ser STANDARD ou EXPRESS."
  }
}

variable "tags" {
  description = "Tags da state machine."
  type        = map(string)
  default     = {}
}

# ---------- Versão e alias ----------

variable "publish" {
  description = "Publica uma nova versão imutável a cada mudança da definição."
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Nome do alias (ex.: live). null = sem alias. Requer publish = true."
  type        = string
  default     = null

  validation {
    condition     = var.alias_name == null || var.publish
    error_message = "alias_name exige publish = true."
  }
}

variable "alias_routing" {
  description = "Versões do alias e peso de cada uma (até 2, somando 100). Vazio = 100% na última versão publicada."
  type = list(object({
    version = number
    weight  = number
  }))
  default = []

  validation {
    condition     = length(var.alias_routing) <= 2
    error_message = "alias_routing aceita no máximo 2 versões."
  }

  validation {
    condition     = length(var.alias_routing) == 0 || sum([for r in var.alias_routing : r.weight]) == 100
    error_message = "A soma dos pesos em alias_routing deve ser 100."
  }

  validation {
    condition     = length(var.alias_routing) == 0 || var.alias_name != null
    error_message = "alias_routing exige alias_name."
  }
}

# ---------- Observabilidade ----------

variable "log_group_arn" {
  description = "ARN do log group do CloudWatch para os logs de execução. null = sem logs."
  type        = string
  default     = null
}

variable "log_level" {
  description = "Nível de log: ALL, ERROR ou FATAL."
  type        = string
  default     = "ERROR"

  validation {
    condition     = contains(["ALL", "ERROR", "FATAL"], var.log_level)
    error_message = "log_level deve ser ALL, ERROR ou FATAL."
  }
}

variable "log_include_execution_data" {
  description = "Inclui input/output das execuções nos logs (cuidado com dados sensíveis)."
  type        = bool
  default     = false
}

variable "tracing_enabled" {
  description = "Habilita o X-Ray."
  type        = bool
  default     = false
}
