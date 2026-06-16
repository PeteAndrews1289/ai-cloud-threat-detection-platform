# AI Cloud Threat Detection Platform

## Overview

This project demonstrates an event-driven AWS cloud security monitoring pipeline integrated with Splunk. It addresses a common cloud security problem: CloudTrail logs are valuable, but they need reliable delivery, parsing, and SIEM integration before they become useful for detection and triage.

The platform captures AWS management activity with CloudTrail, stores logs in S3, uses SNS and SQS for event-driven delivery, and ingests events into Splunk through the Splunk Add-on for AWS. The repository also includes setup notes, architecture documentation, detection query notes, and screenshots showing the AWS-to-Splunk pipeline.

The long-term direction is to extend the platform with an AI-assisted triage layer that can summarize suspicious cloud activity and help analysts understand events faster. The current implementation focuses on the logging and detection foundation.

## Key Features

- Enabled AWS CloudTrail for AWS management event logging.
- Configured S3 as the centralized CloudTrail log storage layer.
- Created SNS notifications for new CloudTrail log objects.
- Created an SQS queue and dead-letter queue for reliable message delivery.
- Configured IAM permissions for Splunk ingestion.
- Integrated Splunk with AWS using the Splunk Add-on for AWS.
- Verified live CloudTrail event ingestion into Splunk.
- Added detection query notes for failed API calls, IAM privilege changes, root usage, and reconnaissance activity.
- Included screenshots of SNS, SQS, IAM, CloudTrail/Splunk ingestion, and pipeline configuration.

## Architecture

The platform uses CloudTrail as the activity source and S3 as the durable log store. When new logs arrive in S3, SNS publishes a notification to SQS. Splunk polls SQS, retrieves the referenced CloudTrail logs, and indexes the events for detection and analysis.

```mermaid
flowchart LR
    AWS[AWS Account Activity] --> CloudTrail[AWS CloudTrail]
    CloudTrail --> S3[S3 Log Bucket]
    S3 --> SNS[SNS Topic]
    SNS --> SQS[SQS Queue]
    SQS --> SplunkTA[Splunk Add-on for AWS]
    SplunkTA --> Splunk[Splunk Enterprise]
    Splunk --> Queries[Detection Queries]
    Queries --> Analyst[Cloud Security Analyst]
```

## Tools & Technologies

### Cloud / Infrastructure

- AWS CloudTrail
- Amazon S3
- Amazon SNS
- Amazon SQS
- IAM

### Security Tools

- Splunk Enterprise
- Splunk Add-on for AWS
- CloudTrail event analysis

### Programming / Scripting

- Splunk Search Processing Language
- AWS configuration workflows
- Markdown-based setup documentation

### Monitoring / Logging

- CloudTrail management events
- S3 log object notifications
- SQS-based Splunk ingestion
- Splunk indexed `aws:cloudtrail` events

### Automation / CI/CD

- Event-driven log delivery through SNS and SQS
- No application CI/CD pipeline is included in this repository

## Security Concepts Demonstrated

This project demonstrates cloud logging architecture, SIEM integration, detection engineering, identity monitoring, and event-driven security data ingestion. It shows how CloudTrail events can be delivered to Splunk in a more scalable and reliable way than manual log downloads.

The detection notes focus on cloud behaviors that matter to analysts: failed API calls, IAM privilege changes, root account usage, and reconnaissance-style `List*` or `Describe*` activity. These detections form a foundation for cloud threat monitoring and triage.

The project also demonstrates the operational value of decoupled ingestion. SNS and SQS help buffer log notifications and make the pipeline more resilient than a direct one-step upload process.

## Implementation Steps

1. Enabled CloudTrail management event logging.
2. Configured S3 as the CloudTrail log destination.
3. Created an SNS topic for new log notifications.
4. Created an SQS queue and dead-letter queue for reliable delivery.
5. Configured an SNS-to-SQS subscription.
6. Added an S3 bucket notification policy so S3 can publish to SNS.
7. Created an IAM user and permissions for Splunk ingestion.
8. Installed and configured the Splunk Add-on for AWS.
9. Configured Splunk to poll SQS and retrieve CloudTrail logs from S3.
10. Verified live CloudTrail event ingestion in Splunk.
11. Documented initial detection queries for cloud security monitoring.

## Results / Findings

The project produced a working AWS-to-Splunk ingestion pipeline for CloudTrail events. Screenshots in the repository show the SNS/SQS components, the SQS input in Splunk, AWS/Splunk configuration, IAM user creation, and live CloudTrail events appearing in Splunk.

The detection notes provide starter searches for failed API calls, IAM privilege changes, root account usage, and reconnaissance activity. These searches establish a foundation for higher-fidelity alerting and future AI-assisted triage.

The project also shows the importance of IAM scoping for security tooling. Splunk needs enough access to read S3 objects and SQS messages, but that access should be limited to the logging resources required for ingestion.

## Screenshots

Existing screenshots in this repository:

- `sns-topic-created.png`
- `sns-topic-policy-s3-publish.png`
- `sns-sqs-subscription.png`
- `sqs-dlq-config.png`
- `sns-sqs-pipeline.png`
- `splunk-sqs-input-active.png`
- `aws-splunk-configuration.png`
- `splunk-cloudtrail-live-events.png`
- `iam-user-created.png`

Suggested additional screenshots:

- `screenshots/cloudtrail-configuration.png`
- `screenshots/s3-bucket-notification.png`
- `screenshots/failed-api-detection.png`
- `screenshots/iam-privilege-change-detection.png`
- `screenshots/root-account-usage-detection.png`
- `screenshots/architecture.png`

## Challenges & Lessons Learned

- Reliable cloud log ingestion requires multiple AWS services to be configured correctly together.
- IAM permissions for SIEM ingestion must balance functionality with least privilege.
- CloudTrail events become much more useful once they are normalized and searchable in a SIEM.
- SNS and SQS add resilience by decoupling log creation from SIEM ingestion.
- The AI triage layer should be added only after the logging and detection foundation is stable.

## Relevance to Security Roles

This project maps to Cloud Security Analyst, SOC Analyst, Detection Engineer, and Security Engineer responsibilities. It demonstrates cloud log pipeline design, CloudTrail analysis, Splunk ingestion, detection query development, and IAM-aware security tooling.

It is also relevant to AI Security Engineer roles because the project lays the groundwork for an AI-assisted security analysis layer on top of cloud telemetry.

## Future Improvements

- Implement the AI triage assistant on top of the Splunk detection workflow.
- Add alert rules for the documented detection queries.
- Add severity, triage steps, and false-positive notes for each detection.
- Add Terraform or CloudFormation to recreate the pipeline repeatably.
- Move screenshots into a dedicated `screenshots/` directory.
- Add sanitized sample CloudTrail events and expected Splunk outputs.
- Add architecture diagrams as both Mermaid and image files.
