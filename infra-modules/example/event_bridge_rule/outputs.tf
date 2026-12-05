output "s3_created_rule_arn" {
  value = module.evt_example_s3_created.rule_arn
}

output "schedule_rule_arn" {
  value = module.evt_example_schedule.rule_arn
}

output "queue_url" {
  value = aws_sqs_queue.events.id
}
