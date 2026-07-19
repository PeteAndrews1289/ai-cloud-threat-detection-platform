# AWS CloudTrail → Splunk Detection Lab

[![Documentation checks](https://github.com/PeteAndrews1289/ai-cloud-threat-detection-platform/actions/workflows/validate.yml/badge.svg)](https://github.com/PeteAndrews1289/ai-cloud-threat-detection-platform/actions/workflows/validate.yml)

> **Repository status — historical and consolidated:** This completed lab remains available as evidence of the original CloudTrail-to-Splunk work. Its bounded telemetry and starter searches continue in the tested [AegisSOAR case study](https://github.com/PeteAndrews1289/aws-automated-soar-playbook), while executable AWS detection hypotheses with synthetic regression fixtures live in the [Detection Engineering Lab](https://github.com/PeteAndrews1289/detection-engineering-lab). No new implementation work is planned here.

A completed, decommissioned lab that routed AWS CloudTrail management events through S3, SNS, and SQS into Splunk for investigation and starter detection development.

> **Portfolio status:** the lab infrastructure and credentials were dismantled after the exercise. AI-assisted triage was a planned extension, not part of the implemented system. Original console captures were removed from the current branch because they contained retired credential identifiers, account IDs, public IPs, and resource names.

![Sanitized CloudTrail to Splunk evidence summary](docs/images/cloudtrail-splunk-evidence.svg)

## What the lab demonstrated

| Evidence | Bounded result |
| --- | ---: |
| CloudTrail events observed in Splunk | 647 |
| Splunk SQS polling interval shown during the lab | 600 seconds |
| Starter SPL searches documented | 6 |
| Implemented data path | CloudTrail → S3 → SNS → SQS → Splunk |
| AI/LLM component | Not implemented |
| Infrastructure as code | Not implemented |

These numbers describe one lab observation, not a scale, latency, or production-readiness benchmark. See [Evidence and limitations](docs/evidence-and-limitations.md).

## Architecture

```mermaid
flowchart LR
    Activity[AWS management activity] --> CloudTrail[CloudTrail]
    CloudTrail --> S3[S3 log bucket]
    S3 --> SNS[SNS notification]
    SNS --> SQS[SQS queue and DLQ]
    SQS --> SplunkTA[Splunk Add-on for AWS]
    SplunkTA --> Splunk[Splunk Enterprise]
    Splunk --> Detections[Starter SPL searches]
    Detections --> Analyst[Analyst triage]
```

S3 provided durable log storage; SNS and SQS decoupled object creation from collection; the Splunk Add-on for AWS polled SQS and retrieved the referenced CloudTrail objects. With the observed 600-second poll interval, this should be described as periodic ingestion—not real-time detection.

## Detection coverage

The repository contains starter searches for:

1. failed AWS API calls;
2. IAM privilege changes;
3. root account usage;
4. reconnaissance-style API activity;
5. security group changes; and
6. S3 policy or ACL changes.

Each search still needs an environment-specific index, schedule, threshold, suppression strategy, and validation fixture before it should become a production alert. The queries and initial triage guidance are in [detections/detection-queries.md](detections/detection-queries.md).

## Engineering decisions and lessons

- **Decoupled delivery:** SQS buffered notifications between AWS storage and Splunk collection, while a dead-letter queue provided a failure destination.
- **Evidence before automation:** confirming searchable CloudTrail data was a prerequisite for alerting or AI-assisted triage.
- **Least privilege matters:** an early manual setup used broader IAM access than a production collector should receive. That configuration was decommissioned and is documented as a limitation, not a recommended pattern.
- **Console configuration is difficult to reproduce:** the lab was configured manually. A credible next version should use Terraform and policy tests.
- **Detection names are not validation:** the six searches are hypotheses until exercised against sanitized fixtures with expected matches and false-positive cases.

## Repository map

```text
architecture/                 Data-flow notes
detections/                   Six starter SPL searches and triage guidance
docs/                         Sanitized evidence summary and limitations
ingestion/                    Splunk collection notes
setup/                        High-level AWS configuration notes
.github/workflows/validate.yml  Documentation and evidence-hygiene checks
```

## Scope boundaries

This repository does **not** claim:

- an implemented AI or LLM triage layer;
- automated response or containment;
- production-grade detection latency;
- reproducible infrastructure as code;
- validated detection precision or recall; or
- a least-privilege reference deployment.

Those boundaries are intentional: the current artifact is evidence of a completed CloudTrail-to-Splunk ingestion and detection-learning exercise.

## Best next iteration

Rather than creating another broad concept repository, the strongest continuation would be to fold this telemetry path into the existing SOAR case study:

1. recreate the AWS path with Terraform and scoped IAM;
2. add sanitized CloudTrail fixtures;
3. express detections as code with ATT&CK mappings, thresholds, expected results, false positives, and triage steps;
4. test detections in CI; and
5. drive an authenticated, auditable analyst-approval workflow from a validated alert.

## Responsible use

Use synthetic or deliberately sanitized telemetry in public examples. Do not commit credentials, access-key identifiers, account IDs, public IPs, customer data, or raw CloudTrail exports. The validation workflow checks the current tree for several common identifier patterns, but it is a guardrail—not a substitute for review.
