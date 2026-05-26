module "lambda" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "8.7.0"

  function_name = var.function_name
  handler       = var.handler
  runtime       = var.runtime
  source_path   = var.source_path

  tags = var.tags
}

# -----------------------------------------------------------------------------
# EventBridge schedule — not provided by the upstream module
# -----------------------------------------------------------------------------
resource "aws_cloudwatch_event_rule" "schedule" {
  count = var.schedule_expression != null ? 1 : 0

  name                = "${var.function_name}-schedule"
  description         = "Triggers ${var.function_name} on a schedule"
  schedule_expression = var.schedule_expression

  tags = var.tags
}

resource "aws_cloudwatch_event_target" "lambda" {
  count = var.schedule_expression != null ? 1 : 0

  rule = aws_cloudwatch_event_rule.schedule[0].name
  arn  = module.lambda.lambda_function_arn
}

resource "aws_lambda_permission" "eventbridge" {
  count = var.schedule_expression != null ? 1 : 0

  statement_id  = "AllowEventBridgeInvoke"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.lambda_function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.schedule[0].arn
}
