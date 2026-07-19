# Architecture Overview

This completed lab implemented a periodically polled AWS security-monitoring pipeline. The observed Splunk SQS input used a 600-second polling interval, so the repository does not claim real-time detection.

## Data Flow

1. AWS CloudTrail captures API activity
2. Logs are stored in S3
3. S3 triggers SNS notifications
4. SNS sends messages to SQS
5. Splunk polls SQS and retrieves logs
6. Events are indexed and searchable in Splunk

## Design benefits

- Decoupled ingestion pipeline
- Event-driven notification delivery with periodic collection
- A useful learning pattern for resilient ingestion

## Limitations

- Configuration was manual; no Terraform or CloudFormation is included.
- The retained evidence does not establish throughput, end-to-end latency, or failure recovery.
- Standard and FIFO SNS/SQS states appeared during setup; the screenshots did not provide a single reproducible final-state record.
- AI-assisted triage and automated response were planned but not implemented.
