# Exemplo: bucket com versionamento, lifecycle, bucket policy, EventBridge e notificação SQS

locals {
  account_id = data.aws_caller_identity.current.account_id
}

module "s3_example" {
  source       = "../../modules/s3"
  project_name = "poc-rag"

  name = "example-documents-${local.account_id}"
  tags = { Owner = "time-rag" }

  # Bucket policy (sem policy_file usa a padrão: nega acesso sem HTTPS)
  policy_file = "s3-template/policy/policy-s3-example-documents.json"
  template_vars = {
    account_id = local.account_id
  }

  # Versionamento e lifecycle
  versioning = true
  transitions = [
    { days = 30, storage_class = "STANDARD_IA" },
    { days = 90, storage_class = "GLACIER" }
  ]
  expiration_days             = 365
  noncurrent_expiration_days  = 30
  abort_multipart_upload_days = 7

  # Eventos: ativa o EventBridge e notifica uma fila SQS diretamente
  eventbridge_enabled = true
  sqs_notifications = [
    { arn = aws_sqs_queue.uploads.arn, filter_prefix = "uploads/", filter_suffix = ".pdf" }
  ]
  # sns_notifications    = [{ arn = "<arn do tópico>", events = ["s3:ObjectRemoved:*"] }]
  # lambda_notifications = [{ arn = "<arn do alias da lambda>" }]  # a Lambda precisa de resource policy liberando s3

  depends_on = [aws_sqs_queue_policy.uploads]
}

# Fila de destino (fora do módulo: a policy da fila é responsabilidade de quem a cria)
resource "aws_sqs_queue" "uploads" {
  name = "sqs-example-uploads"
}

resource "aws_sqs_queue_policy" "uploads" {
  queue_url = aws_sqs_queue.uploads.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowS3"
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.uploads.arn
      Condition = {
        ArnLike      = { "aws:SourceArn" = "arn:aws:s3:::s3-example-documents-${local.account_id}" }
        StringEquals = { "aws:SourceAccount" = local.account_id }
      }
    }]
  })
}
