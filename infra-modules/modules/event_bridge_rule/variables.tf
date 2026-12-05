variable "project_name" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_name)) > 0
    error_message = "project_name não pode ser vazio."
  }
}

variable "name" {
  description = "Nome da regra (vira evt-<name>-rule)."
  type        = string
}

variable "description" {
  description = "Descrição da regra."
  type        = string
  default     = null
}

variable "event_bus_name" {
  description = "Event bus da regra."
  type        = string
  default     = "default"
}

variable "state" {
  description = "Estado da regra: ENABLED ou DISABLED."
  type        = string
  default     = "ENABLED"

  validation {
    condition     = contains(["ENABLED", "DISABLED"], var.state)
    error_message = "state deve ser ENABLED ou DISABLED."
  }
}

variable "tags" {
  description = "Tags da regra."
  type        = map(string)
  default     = {}
}

# ---------- Gatilho: padrão de evento OU agendamento ----------

variable "event_pattern_file" {
  description = "Caminho do template JSON do event pattern. Use este OU schedule_expression."
  type        = string
  default     = null

  validation {
    condition     = (var.event_pattern_file == null) != (var.schedule_expression == null)
    error_message = "Informe exatamente um gatilho: event_pattern_file ou schedule_expression."
  }
}

variable "template_vars" {
  description = "Variáveis aplicadas no template do event pattern."
  type        = map(string)
  default     = {}
}

variable "schedule_expression" {
  description = "Agendamento, ex.: rate(5 minutes) ou cron(0 12 * * ? *). Só no event bus default."
  type        = string
  default     = null

  validation {
    condition     = var.schedule_expression == null || var.event_bus_name == "default"
    error_message = "schedule_expression só é suportado no event bus default."
  }

  validation {
    condition     = var.schedule_expression == null || can(regex("^(rate|cron)\(.+\)$", var.schedule_expression))
    error_message = "schedule_expression deve ser rate(...) ou cron(...)."
  }
}

# ---------- Alvos ----------

variable "targets" {
  description = "Alvos da regra (SNS, SQS, Lambda, Step Functions...). Máximo 5."
  type = list(object({
    arn              = string
    id               = optional(string)
    role_arn         = optional(string) # obrigatório para Step Functions
    input            = optional(string) # JSON fixo enviado ao alvo
    input_path       = optional(string) # JSONPath do evento enviado ao alvo
    message_group_id = optional(string) # obrigatório para SQS FIFO
    dead_letter_arn  = optional(string) # fila SQS para eventos que falharem
    input_transformer = optional(object({
      input_paths    = optional(map(string), {})
      input_template = string
    }))
    retry_policy = optional(object({
      maximum_event_age_in_seconds = optional(number, 86400)
      maximum_retry_attempts       = optional(number, 185)
    }))
  }))
  default = []

  validation {
    condition     = length(var.targets) <= 5
    error_message = "Uma regra do EventBridge aceita no máximo 5 alvos."
  }

  validation {
    condition = alltrue([
      for t in var.targets : !can(regex(":states:", t.arn)) || t.role_arn != null
    ])
    error_message = "Alvos Step Functions exigem role_arn (role que o EventBridge assume para iniciar a execução)."
  }

  validation {
    condition = alltrue([
      for t in var.targets : length(compact([t.input, t.input_path, try(t.input_transformer.input_template, null)])) <= 1
    ])
    error_message = "Use apenas um entre input, input_path e input_transformer em cada alvo."
  }
}
