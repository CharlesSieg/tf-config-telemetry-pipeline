variable "project_name" {
  description = "Project name used as a prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "allow_unauthenticated_identities" {
  description = "Let signed-out users send telemetry with guest credentials from the identity pool"
  type        = bool
  default     = true
}

variable "firehose_buffer_size_mb" {
  description = "Firehose buffer size in MB before delivery to S3"
  type        = number
  default     = 5

  validation {
    condition     = var.firehose_buffer_size_mb >= 1 && var.firehose_buffer_size_mb <= 128
    error_message = "Buffer size must be between 1 and 128 MB."
  }
}

variable "firehose_buffer_interval_seconds" {
  description = "Firehose buffer interval in seconds before delivery to S3"
  type        = number
  default     = 300

  validation {
    condition     = var.firehose_buffer_interval_seconds >= 60 && var.firehose_buffer_interval_seconds <= 900
    error_message = "Buffer interval must be between 60 and 900 seconds."
  }
}

variable "s3_lifecycle_ia_days" {
  description = "Days before transitioning objects to Infrequent Access storage class"
  type        = number
  default     = 30
}

variable "s3_lifecycle_expiration_days" {
  description = "Days before expiring objects"
  type        = number
  default     = 90
}

variable "glue_crawler_schedule" {
  description = "Cron expression for the Glue crawler schedule"
  type        = string
  default     = "cron(0 */6 * * ? *)"
}
