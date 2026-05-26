variable "name" {
  description = "The name of the SNS topic."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the topic."
  type        = map(string)
  default     = {}
}

variable "kms_master_key_id" {
  description = "The ARN of the KMS key to use for server-side encryption. If null, encryption is disabled."
  type        = string
  default     = null
}
