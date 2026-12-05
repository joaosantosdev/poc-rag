# Exemplo: uma regra por padrão de evento (S3) e uma por agendamento, ambas com alvo SQS

locals {
  account_id = data.aws_caller_identity.current.account_id
}

module "evt_example_s3_created" {
  source       = "../../modules/event_bridge_rule"
  project_name = "poc-rag"

  name               = "example-s3-created"
  description        = "Objeto criado no bucket de exemplo"
  event_pattern_file = "evt-template/pattern/evt-example-s3-created.json"
  template_vars = {
    bucket_name = "s3-example-documents-${local.account_id}"
  }

  targets = [
    {
      id  = "sqs-example-events"
      arn = aws_sqs_queue.events.arn
      # Envia só parte do evento para o alvo
      input_transformer = {
        input_paths = {
          bucket = "$.detail.bucket.name"
          key    = "$.detail.object.key"
        }
        input_template = "{\"bucket\": <bucket>, \"key\": <key>}"
      }
      dead_letter_arn = aws_sqs_queue.dlq.arn
      retry_policy = {
        maximum_event_age_in_seconds = 3600
        maximum_retry_attempts       = 3
      }
    }
  ]

  tags = { Owner = "time-rag" }
}

module "evt_example_schedule" {
  source       = "../../modules/event_bridge_rule"
  project_name = "poc-rag"

  name                = "example-schedule"
  description         = "Dispara a cada 5 minutos"
  schedule_expression = "rate(5 minutes)"
  state               = "DISABLED"

  targets = [
    {
      arn   = aws_sqs_queue.events.arn
      input = jsonencode({ origin = "schedule" })
    }
  ]
}

# Alvos (fora do módulo: a policy da fila é responsabilidade de quem a cria)
resource "aws_sqs_queue" "events" {
  name = "sqs-example-events"
}

resource "aws_sqs_queue" "dlq" {
  name = "sqs-example-events-dlq"
}

resource "aws_sqs_queue_policy" "events" {
  queue_url = aws_sqs_queue.events.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowEventBridge"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.events.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = [
            module.evt_example_s3_created.rule_arn,
            module.evt_example_schedule.rule_arn,
          ]
        }
      }
    }]
  })
}

resource "aws_sqs_queue_policy" "dlq" {
  queue_url = aws_sqs_queue.dlq.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowEventBridgeDlq"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.dlq.arn
      Condition = {
        ArnEquals = { "aws:SourceArn" = module.evt_example_s3_created.rule_arn }
      }
    }]
  })
}
