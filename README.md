# iOS Telemetry Pipeline: Terraform

Terraform configuration for deploying a serverless iOS telemetry pipeline on AWS.

## Architecture

```mermaid
flowchart LR
  A[iOS App<br/>AmplifyFirehoseClient] -.->|gets temporary credentials| B[Cognito<br/>Identity Pool]
  A -->|PutRecordBatch| C[Amazon Data<br/>Firehose]
  C --> D[Amazon S3]
  D --> E[AWS Glue]
  E --> F[Amazon Athena]
```

The app records events with the Amplify Swift Firehose client, using short-lived credentials from the Cognito identity pool. Earlier versions put Amazon Pinpoint in front of Firehose; AWS ended Pinpoint support on October 30, 2026, and recommends sending events from the Amplify SDK straight to Kinesis.

## Resources Created

- **Amazon Cognito identity pool.** Vends temporary AWS credentials to the app (guest access on by default).
- **Amazon Data Firehose.** Delivery stream with GZIP compression and Hive-style date partitioning.
- **S3 Buckets.** Raw telemetry storage (with lifecycle policies) and Athena query results.
- **AWS Glue.** Catalog database and scheduled crawler for schema discovery.
- **Amazon Athena.** Workgroup with enforced configuration and cost controls.
- **IAM Roles.** Least-privilege roles for the app (`firehose:PutRecordBatch` on the one stream), Firehose, and Glue.

## Usage

```bash
terraform init
terraform plan -var="project_name=myapp" -var="environment=dev"
terraform apply -var="project_name=myapp" -var="environment=dev"
```

## Connecting the iOS app

Give the app the `identity_pool_id` and `firehose_delivery_stream_name` outputs. Configure Amplify Auth with the identity pool, create an `AmplifyFirehoseClient` with its credentials provider, and record one JSON object per record, ending each with a newline (Firehose adds no delimiter, and Athena reads one object per line).

Treat the app role as public: anyone with the app can extract its credentials. It can call `firehose:PutRecordBatch` on this stream and nothing else.

## Testing

The tests apply the whole configuration against a mocked AWS provider, with no credentials and no real resources (Terraform 1.7 or later):

```bash
terraform init
terraform test
```

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `project_name` | (required) | Project name used in resource naming |
| `environment` | `dev` | Environment (dev, staging, prod) |
| `aws_region` | `us-east-1` | AWS region |
| `allow_unauthenticated_identities` | `true` | Let signed-out users send telemetry with guest credentials |
| `firehose_buffer_size_mb` | `5` | Firehose buffer size in MB (1-128) |
| `firehose_buffer_interval_seconds` | `300` | Firehose buffer interval in seconds (60-900) |
| `s3_lifecycle_ia_days` | `30` | Days before transitioning to Infrequent Access |
| `s3_lifecycle_expiration_days` | `90` | Days before object expiration |
| `glue_crawler_schedule` | `cron(0 */6 * * ? *)` | Glue crawler schedule expression |

## Related

- [Pulumi implementation](https://github.com/CharlesSieg/pul-py-config-telemetry-pipeline)
- [Architecture article](https://charlessieg.com/articles/ios-telemetry-pipeline-kinesis-glue-athena.html)
