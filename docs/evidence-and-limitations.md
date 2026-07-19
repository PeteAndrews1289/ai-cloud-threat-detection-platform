# Evidence and limitations

## Sanitized evidence register

| Claim | Source observed during the completed lab | Public representation |
| --- | --- | --- |
| CloudTrail data reached Splunk | Splunk search result showing 647 events | Count retained; raw event rows and screenshot removed |
| Splunk polled the SQS input | Splunk Add-on input configuration showing a 600-second interval | Interval retained; credential and resource fields removed |
| AWS notification path existed | AWS console views of S3/SNS/SQS setup | Service-level data flow retained; account and resource identifiers removed |
| IAM was configured for collection | IAM console view | Overbroad early policy is disclosed; credential identifier and screenshot removed |
| Six detection hypotheses were drafted | Repository SPL notes | Queries retained with explicit validation caveats |

## Why the original screenshots are absent

The source captures mixed useful evidence with retired access-key identifiers, an AWS account ID, public IP information, specific resource names, and an early broad IAM policy. The underlying lab and keys were dismantled, but leaving identifiers in a current portfolio branch would still demonstrate weak evidence handling. The captures therefore remain recoverable through Git history while the proposed current tree contains only a sanitized, derived summary.

This is not a claim that the historic files are purged from GitHub. If permanent erasure is required, repository history must be rewritten and any affected credentials must be revoked independently.

## Interpretation limits

- **647 events** is the result visible in one lab search, not an ingest capacity measurement.
- **600 seconds** is the configured polling interval visible during the exercise, not measured end-to-end latency.
- The console sequence included both Standard and FIFO resource states; it did not preserve enough sanitized evidence to assert one reproducible final configuration.
- No raw event corpus was retained for public replay, so the six searches have not been regression-tested here.
- No AI model, prompt, evaluation, automated response, or analyst-assistance feature was implemented.
- The lab was manually configured and later dismantled; setup notes are educational context, not a deployable reference architecture.

## Evidence needed for a stronger rebuild

1. Terraform with least-privilege policy tests and a complete teardown path.
2. Synthetic CloudTrail fixtures containing both matching and benign events.
3. Detection metadata: hypothesis, data source, ATT&CK mapping, schedule, threshold, severity, suppression, false positives, and triage.
4. CI that executes searches against fixtures and verifies expected matches.
5. A sanitized run manifest with timestamp, code revision, fixture hashes, result counts, and tool versions.
