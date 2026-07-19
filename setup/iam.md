# IAM Configuration

- Created an IAM principal for the decommissioned Splunk ingestion lab.
- The intended permissions were limited to reading the relevant S3 log objects and consuming the relevant SQS messages.
- An early console capture showed broader administrator access. That was not a least-privilege design and must not be copied into a new deployment.

## Purpose
For a future rebuild, use a dedicated role, scoped resource ARNs, short-lived credentials where supported, and automated policy tests. Do not use `AdministratorAccess` for a log collector.
