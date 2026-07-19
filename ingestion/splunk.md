# Splunk Integration

- Installed Splunk Enterprise
- Installed Splunk Add-on for AWS
- Configured SQS-based S3 input
- Connected the decommissioned lab account to Splunk
- Observed a 600-second SQS polling interval

## Result

The bounded lab run showed 647 searchable CloudTrail events in Splunk. This confirms ingestion for that exercise; it does not establish production throughput or real-time latency.

## Example Query

index=<configured-index> sourcetype=aws:cloudtrail

Replace `<configured-index>` with the local index name before running the search.
