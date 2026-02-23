# iOS Telemetry Pipeline: Terraform

Terraform configuration for deploying a serverless iOS telemetry pipeline on AWS.

## Architecture

```
iOS App → Amazon Pinpoint → Kinesis Data Firehose → S3 → AWS Glue → Amazon Athena
```

## Resources Created

- **Amazon Pinpoint.** Application with event stream forwarding to Firehose.
- **Kinesis Data Firehose.** Delivery stream with GZIP compression and Hive-style date partitioning.
- **S3 Buckets.** Raw telemetry storage (with lifecycle policies) and Athena query results.
- **AWS Glue.** Catalog database and scheduled crawler for schema discovery.
- **Amazon Athena.** Workgroup with enforced configuration and cost controls.
- **IAM Roles.** Least-privilege roles for Pinpoint, Firehose, and Glue.

## Usage

```bash
terraform init
terraform plan -var="project_name=myapp" -var="environment=dev"
terraform apply -var="project_name=myapp" -var="environment=dev"
```

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `project_name` | (required) | Project name used in resource naming |
| `environment` | `dev` | Environment (dev, staging, prod) |
| `aws_region` | `us-east-1` | AWS region |
| `firehose_buffer_size_mb` | `5` | Firehose buffer size in MB (1-128) |
| `firehose_buffer_interval_seconds` | `300` | Firehose buffer interval in seconds (60-900) |
| `s3_lifecycle_ia_days` | `30` | Days before transitioning to Infrequent Access |
| `s3_lifecycle_expiration_days` | `90` | Days before object expiration |
| `glue_crawler_schedule` | `cron(0 */6 * * ? *)` | Glue crawler schedule expression |

## Related

- [Pulumi implementation](https://github.com/CharlesSieg/pul-py-config-telemetry-pipeline)
- [Architecture article](https://charlessieg.com/articles/ios-telemetry-pipeline-kinesis-glue-athena.html)
