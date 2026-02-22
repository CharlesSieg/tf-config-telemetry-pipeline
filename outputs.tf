output "pinpoint_application_id" {
  description = "Pinpoint application ID"
  value       = aws_pinpoint_app.telemetry.application_id
}

output "telemetry_bucket_name" {
  description = "S3 bucket name for raw telemetry data"
  value       = aws_s3_bucket.telemetry.id
}

output "telemetry_bucket_arn" {
  description = "S3 bucket ARN for raw telemetry data"
  value       = aws_s3_bucket.telemetry.arn
}

output "athena_results_bucket_name" {
  description = "S3 bucket name for Athena query results"
  value       = aws_s3_bucket.athena_results.id
}

output "firehose_delivery_stream_arn" {
  description = "Kinesis Firehose delivery stream ARN"
  value       = aws_kinesis_firehose_delivery_stream.telemetry.arn
}

output "glue_database_name" {
  description = "Glue catalog database name"
  value       = aws_glue_catalog_database.telemetry.name
}

output "athena_workgroup_name" {
  description = "Athena workgroup name"
  value       = aws_athena_workgroup.telemetry.name
}
