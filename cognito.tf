# The app sends telemetry straight to Firehose with the Amplify Swift Firehose
# client (AmplifyFirehoseClient). The identity pool vends it short-lived AWS
# credentials for the app role in iam.tf, which can call one action on one stream.

resource "aws_cognito_identity_pool" "telemetry" {
  # Identity pool names allow only word characters and spaces.
  identity_pool_name               = "${replace(local.name_prefix, "-", "_")}_telemetry"
  allow_unauthenticated_identities = var.allow_unauthenticated_identities
  allow_classic_flow               = false
}

resource "aws_cognito_identity_pool_roles_attachment" "telemetry" {
  identity_pool_id = aws_cognito_identity_pool.telemetry.id

  roles = merge(
    { authenticated = aws_iam_role.app_firehose.arn },
    var.allow_unauthenticated_identities ? { unauthenticated = aws_iam_role.app_firehose.arn } : {}
  )
}
