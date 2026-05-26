variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "handler" {
  description = "Lambda function handler (filename.function_name)."
  type        = string
  default     = "index.handler"
}

variable "runtime" {
  description = "Lambda runtime identifier."
  type        = string
  default     = "python3.12"
}

variable "source_path" {
  description = "Path to the directory containing the Lambda function source code."
  type        = any
}

variable "schedule_expression" {
  description = "EventBridge schedule expression (e.g. rate(5 minutes) or cron(0 12 * * ? *)). If not provided, no schedule is created."
  type        = string
  default     = null
}

variable "tags" {
  description = "Map of tags to apply to all resources."
  type        = map(string)
  default     = {}
}
