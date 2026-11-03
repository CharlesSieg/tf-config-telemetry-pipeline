# Runs the whole configuration against a mocked AWS provider: no credentials,
# no real resources. Run with: terraform init && terraform test

mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_resource "aws_cognito_identity_pool" {
    defaults = {
      id = "us-east-1:00000000-0000-0000-0000-000000000000"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_kinesis_firehose_delivery_stream" {
    defaults = {
      arn = "arn:aws:firehose:us-east-1:123456789012:deliverystream/mock"
    }
  }

  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::mock"
    }
  }
}

variables {
  project_name = "myapp"
}

run "guests_allowed" {
  command = apply

  assert {
    condition     = aws_cognito_identity_pool.telemetry.identity_pool_name == "myapp_dev_telemetry"
    error_message = "Identity pool name must use only word characters"
  }

  assert {
    condition     = aws_cognito_identity_pool.telemetry.allow_unauthenticated_identities && !aws_cognito_identity_pool.telemetry.allow_classic_flow
    error_message = "Guests are on by default, and only through the enhanced flow"
  }

  assert {
    condition = jsondecode(aws_iam_role.app_firehose.assume_role_policy).Statement[0].Condition == {
      StringEquals             = { "cognito-identity.amazonaws.com:aud" = "us-east-1:00000000-0000-0000-0000-000000000000" }
      "ForAnyValue:StringLike" = { "cognito-identity.amazonaws.com:amr" = ["authenticated", "unauthenticated"] }
    }
    error_message = "App role must trust only this identity pool"
  }

  assert {
    condition = jsondecode(aws_iam_role_policy.app_firehose.policy).Statement == [{
      Effect   = "Allow"
      Action   = "firehose:PutRecordBatch"
      Resource = "arn:aws:firehose:us-east-1:123456789012:deliverystream/mock"
    }]
    error_message = "App role may only call PutRecordBatch on the telemetry stream"
  }

  assert {
    condition     = toset(keys(aws_cognito_identity_pool_roles_attachment.telemetry.roles)) == toset(["authenticated", "unauthenticated"])
    error_message = "Signed-in users and guests both get the app role"
  }
}

run "guests_off" {
  command = apply

  variables {
    allow_unauthenticated_identities = false
  }

  assert {
    condition     = !aws_cognito_identity_pool.telemetry.allow_unauthenticated_identities
    error_message = "Guest access must be off"
  }

  assert {
    condition     = jsondecode(aws_iam_role.app_firehose.assume_role_policy).Statement[0].Condition["ForAnyValue:StringLike"]["cognito-identity.amazonaws.com:amr"] == ["authenticated"]
    error_message = "App role must trust only signed-in users"
  }

  assert {
    condition     = toset(keys(aws_cognito_identity_pool_roles_attachment.telemetry.roles)) == toset(["authenticated"])
    error_message = "Only signed-in users get the app role"
  }
}
