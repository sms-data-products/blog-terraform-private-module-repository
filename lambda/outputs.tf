output "function_name" {
  description = "Name of the Lambda function."
  value       = module.lambda.lambda_function_name
}

output "function_arn" {
  description = "ARN of the Lambda function."
  value       = module.lambda.lambda_function_arn
}

output "schedule_rule_arn" {
  description = "ARN of the EventBridge schedule rule. Null if schedule_expression was not provided."
  value       = var.schedule_expression != null ? aws_cloudwatch_event_rule.schedule[0].arn : null
}
