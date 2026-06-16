# CloudTrail Detection Queries

These searches are starter detections for AWS CloudTrail events ingested into Splunk through the S3/SNS/SQS pipeline. Adjust indexes and sourcetypes to match the local Splunk configuration.

## Failed API Calls

```spl
index=* sourcetype=aws:cloudtrail errorCode=*
| table _time eventSource eventName errorCode errorMessage userIdentity.arn sourceIPAddress userAgent
| sort -_time
```

Security value: failed calls can indicate permission probing, misconfiguration, or attempted access to unavailable features.

## IAM Privilege Changes

```spl
index=* sourcetype=aws:cloudtrail
eventName IN ("AttachUserPolicy","AttachRolePolicy","PutUserPolicy","PutRolePolicy","CreatePolicy","CreatePolicyVersion","SetDefaultPolicyVersion")
| table _time eventName userIdentity.arn sourceIPAddress requestParameters.userName requestParameters.roleName requestParameters.policyArn
| sort -_time
```

Security value: IAM policy changes can create or expand privileges.

## Root Account Usage

```spl
index=* sourcetype=aws:cloudtrail userIdentity.type=Root
| table _time eventSource eventName sourceIPAddress userAgent errorCode
| sort -_time
```

Security value: root account activity should be rare and reviewed carefully.

## Reconnaissance Activity

```spl
index=* sourcetype=aws:cloudtrail
| search eventName="List*" OR eventName="Describe*" OR eventName="Get*"
| stats count values(eventName) as actions values(eventSource) as services by userIdentity.arn sourceIPAddress
| sort -count
```

Security value: high-volume listing and describing can indicate discovery before abuse.

## Security Group Changes

```spl
index=* sourcetype=aws:cloudtrail
eventName IN ("AuthorizeSecurityGroupIngress","AuthorizeSecurityGroupEgress","RevokeSecurityGroupIngress","RevokeSecurityGroupEgress","CreateSecurityGroup","DeleteSecurityGroup")
| table _time eventName userIdentity.arn sourceIPAddress requestParameters.groupId requestParameters.groupName errorCode
| sort -_time
```

Security value: security group changes can expose services or modify network boundaries.

## S3 Bucket Policy or ACL Changes

```spl
index=* sourcetype=aws:cloudtrail
eventName IN ("PutBucketPolicy","DeleteBucketPolicy","PutBucketAcl","PutPublicAccessBlock","DeletePublicAccessBlock")
| table _time eventName userIdentity.arn sourceIPAddress requestParameters.bucketName errorCode
| sort -_time
```

Security value: S3 permission changes can expose sensitive data or weaken storage controls.

## Triage Guidance

- Start with actor, source IP, event name, and error code.
- Check whether the action is expected for that role or user.
- Correlate read-only enumeration with later write actions.
- Prioritize root usage, IAM policy changes, security group changes, and public-access storage changes.
