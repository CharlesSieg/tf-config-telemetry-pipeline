resource "aws_pinpoint_app" "telemetry" {
  name = "${local.name_prefix}-telemetry"
}

resource "aws_pinpoint_event_stream" "telemetry" {
  application_id         = aws_pinpoint_app.telemetry.application_id
  destination_stream_arn = aws_kinesis_firehose_delivery_stream.telemetry.arn
  role_arn               = aws_iam_role.pinpoint_firehose.arn
}
