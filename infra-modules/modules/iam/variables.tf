variable "project_name" {
  description = "Nome do projeto. Vira a tag padrão Project em todos os recursos."
  type        = string

  validation {
    condition     = length(trimspace(var.project_name)) > 0
    error_message = "project_name não pode ser vazio."
  }
}

variable "policies" {
  description = "Policies gerenciadas. A chave vira o nome (policy-<chave>); file é o template JSON, relativo à pasta onde o terraform roda."
  type = map(object({
    file = string
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "roles" {
  description = "Roles. A chave vira o nome (role-<chave>); policies são chaves de var.policies anexadas à role."
  type = map(object({
    assume_policy_file = string
    policies           = optional(list(string), [])
    tags               = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue(flatten([
      for r in values(var.roles) : [for p in r.policies : contains(keys(var.policies), p)]
    ]))
    error_message = "Toda policy listada em roles[*].policies deve existir em var.policies."
  }
}

variable "template_vars" {
  description = "Variáveis aplicadas nos templates. function_name (= chave da policy/role) é injetada automaticamente."
  type        = map(string)
  default     = {}
}
