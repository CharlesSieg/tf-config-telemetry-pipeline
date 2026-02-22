resource "aws_athena_workgroup" "telemetry" {
  name = "${local.name_prefix}-telemetry"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true

    bytes_scanned_cutoff_per_query = 1073741824 # 1 GB

    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_results.id}/results/"

      encryption_configuration {
        encryption_option = "SSE_KMS"
      }
    }
  }
}

resource "aws_athena_named_query" "events_by_day" {
  name      = "${local.name_prefix}-events-by-day"
  workgroup = aws_athena_workgroup.telemetry.id
  database  = aws_glue_catalog_database.telemetry.name

  query = <<-EOQ
    SELECT year, month, day, COUNT(*) as event_count
    FROM ${aws_glue_catalog_database.telemetry.name}.data
    GROUP BY year, month, day
    ORDER BY year DESC, month DESC, day DESC
    LIMIT 30;
  EOQ
}

resource "aws_athena_named_query" "top_event_types" {
  name      = "${local.name_prefix}-top-event-types"
  workgroup = aws_athena_workgroup.telemetry.id
  database  = aws_glue_catalog_database.telemetry.name

  query = <<-EOQ
    SELECT event_type, COUNT(*) as event_count
    FROM ${aws_glue_catalog_database.telemetry.name}.data
    GROUP BY event_type
    ORDER BY event_count DESC
    LIMIT 20;
  EOQ
}
