# poc-rag-infra

Biblioteca de módulos Terraform (AWS) da POC de RAG. Este repositório **não é aplicado diretamente**:
os módulos são consumidos por outros repositórios. A pasta `example/` mostra como usar cada um.

## Estrutura

```
modules/
  iam/                # policies + roles (templates JSON + template_vars)
  s3/                 # bucket, versionamento, lifecycle, bucket policy, EventBridge e notificações
  lambda/             # função, código (pasta/zip/S3), versão + alias, resource policy, VPC e banco
  api_gateway/        # só o recurso da API (REST ou HTTP); rotas/stage são publicados em outro repo
  step_function/      # state machine via template, versões publicadas e alias
  event_bridge_rule/  # regra (event pattern via template ou agendamento) e alvos
example/
  <módulo>/           # um exemplo independente por módulo
  complete/           # fluxo completo: S3 -> EventBridge -> Step Function -> Lambda, API Gateway
```

## Padrão dos módulos

- Um recurso principal por módulo (sem `for_each` no nível do módulo).
- Prefixo/sufixo de nome em `locals.tf` (`s3-`, `lmb-`, `apigw-`, `sfn-`, `evt-<nome>-rule`, `policy-`, `role-`).
- Policies, definições e patterns vêm de **arquivo de template + `template_vars`**, com caminho relativo
  à pasta onde o `terraform` é executado.
- Cada módulo cuida só da policy do próprio recurso.
- Todo módulo recebe `project_name` e aplica as tags padrão `Project`, `Module` e `ModuleVersion`
  (definidas em `locals.tf` de cada módulo; atualize `module_version` a cada release do módulo).

## Rodando um exemplo

Pré-requisitos: Terraform >= 1.10 e credenciais AWS configuradas.

```sh
cd example/s3
terraform init
terraform plan
```
