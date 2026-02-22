resource "aws_glue_catalog_database" "telemetry" {
  name = replace("${local.name_prefix}-telemetry", "-", "_")
}

resource "aws_glue_crawler" "telemetry" {
  database_name = aws_glue_catalog_database.telemetry.name
  name          = "${local.name_prefix}-telemetry"
  role          = aws_iam_role.glue_crawler.arn
  schedule      = var.glue_crawler_schedule

  s3_target {
    path = "s3://${aws_s3_bucket.telemetry.id}/data/"
  }

  schema_change_policy {
    delete_behavior = "LOG"
    update_behavior = "UPDATE_IN_DATABASE"
  }

  recrawl_policy {
    recrawl_behavior = "CRAWL_NEW_FOLDERS_ONLY"
  }

  configuration = jsonencode({
    Version = 1.0
    Grouping = {
      TableGroupingPolicy = "CombineCompatibleSchemas"
    }
  })
}
