variable "bucket_name" {
  description = "The name of the bucket."
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, prod)."
  type        = string
}

variable "kms_key_arn" {
  description = "The ARN of the KMS key for encryption."
  type        = string
}

variable "versioning_enabled" {
  description = "Enable S3 versioning on the bucket."
  type        = bool
  default     = true
}

variable "logging_bucket_id" {
  description = "The ID of the bucket to send access logs to. If null, logging is disabled."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow destroying the bucket even if it contains objects (use for Dev)."
  type        = bool
  default     = false
}

variable "lifecycle_rules" {
  description = "List of lifecycle rules."
  type        = any
  default     = []
}
