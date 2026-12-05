resource "aws_s3_bucket" "bucket" {
  bucket = "${local.s3_prefix}${var.name}"
  tags   = merge(var.tags, local.default_tags)
}

# ---------- Bucket policy ----------

# Policy padrão: nega qualquer acesso que não use HTTPS
data "aws_iam_policy_document" "default" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.bucket.arn,
      "${aws_s3_bucket.bucket.arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "policy" {
  bucket = aws_s3_bucket.bucket.id
  policy = local.bucket_policy
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.bucket.id

  versioning_configuration {
    status = var.versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.bucket.id

  rule {
    id     = "${var.name}-lifecycle"
    status = "Enabled"

    filter {}

    dynamic "transition" {
      for_each = var.transitions
      content {
        days          = transition.value.days
        storage_class = transition.value.storage_class
      }
    }

    dynamic "expiration" {
      for_each = var.expiration_days != null ? [var.expiration_days] : []
      content {
        days = expiration.value
      }
    }

    dynamic "noncurrent_version_expiration" {
      for_each = var.noncurrent_expiration_days != null ? [var.noncurrent_expiration_days] : []
      content {
        noncurrent_days = noncurrent_version_expiration.value
      }
    }

    dynamic "abort_incomplete_multipart_upload" {
      for_each = var.abort_multipart_upload_days != null ? [var.abort_multipart_upload_days] : []
      content {
        days_after_initiation = abort_incomplete_multipart_upload.value
      }
    }
  }

  # Lifecycle deve ser aplicado depois do versionamento
  depends_on = [aws_s3_bucket_versioning.versioning]
}

# ---------- Notificações (EventBridge / SQS / SNS) ----------

resource "aws_s3_bucket_notification" "notification" {
  count       = local.notification_enabled ? 1 : 0
  bucket      = aws_s3_bucket.bucket.id
  eventbridge = var.eventbridge_enabled

  dynamic "queue" {
    for_each = var.sqs_notifications
    content {
      queue_arn     = queue.value.arn
      events        = queue.value.events
      filter_prefix = queue.value.filter_prefix
      filter_suffix = queue.value.filter_suffix
    }
  }

  dynamic "topic" {
    for_each = var.sns_notifications
    content {
      topic_arn     = topic.value.arn
      events        = topic.value.events
      filter_prefix = topic.value.filter_prefix
      filter_suffix = topic.value.filter_suffix
    }
  }

  dynamic "lambda_function" {
    for_each = var.lambda_notifications
    content {
      lambda_function_arn = lambda_function.value.arn
      events              = lambda_function.value.events
      filter_prefix       = lambda_function.value.filter_prefix
      filter_suffix       = lambda_function.value.filter_suffix
    }
  }
}
