# CloudTrail Detection Queries

These searches are unvalidated starter hypotheses for AWS CloudTrail events ingested into Splunk through the S3/SNS/SQS pipeline. Replace `index=<configured-index>` and adjust field extraction for the local environment. Before alerting, add a schedule, threshold, suppression logic, synthetic fixtures, expected results, and false-positive tests.

| Search | Initial severity | ATT&CK starting point | Common benign cause |
| --- | --- | --- | --- |
| Failed API calls | Low | Behavior-dependent; do not map a failure alone | permission or configuration mistakes |
| IAM privilege changes | High | [T1098.003 Additional Cloud Roles](https://attack.mitre.org/techniques/T1098/003/), when the change adds cloud permissions | approved identity administration |
| Root account usage | High | [T1078.004 Cloud Accounts](https://attack.mitre.org/techniques/T1078/004/), only when evidence indicates account abuse | break-glass administration |
| Reconnaissance activity | Medium | [T1580 Cloud Infrastructure Discovery](https://attack.mitre.org/techniques/T1580/) | inventory and monitoring tools |
| Security group changes | Medium | [T1562.007 Disable or Modify Cloud Firewall](https://attack.mitre.org/techniques/T1562/007/), when the change weakens controls | approved network change |
| S3 policy or ACL changes | High | Behavior-dependent; a permission change alone is not data collection | approved storage administration |

ATT&CK mappings describe confirmed adversary behavior, not merely an API event name. These starting points must be reviewed against the actor, intent, sequence, and effect before assigning a mapping to an alert.

## Failed API Calls

```spl
index=<configured-index> sourcetype=aws:cloudtrail errorCode=*
| table _time eventSource eventName errorCode errorMessage userIdentity.arn sourceIPAddress userAgent
| sort -_time
```

Security value: failed calls can indicate permission probing, misconfiguration, or attempted access to unavailable features.

## IAM Privilege Changes

```spl
index=<configured-index> sourcetype=aws:cloudtrail
eventName IN ("AttachUserPolicy","AttachRolePolicy","PutUserPolicy","PutRolePolicy","CreatePolicy","CreatePolicyVersion","SetDefaultPolicyVersion")
| table _time eventName userIdentity.arn sourceIPAddress requestParameters.userName requestParameters.roleName requestParameters.policyArn
| sort -_time
```

Security value: IAM policy changes can create or expand privileges.

## Root Account Usage

```spl
index=<configured-index> sourcetype=aws:cloudtrail userIdentity.type=Root
| table _time eventSource eventName sourceIPAddress userAgent errorCode
| sort -_time
```

Security value: root account activity should be rare and reviewed carefully.

## Reconnaissance Activity

```spl
index=<configured-index> sourcetype=aws:cloudtrail
| search eventName="List*" OR eventName="Describe*" OR eventName="Get*"
| stats count values(eventName) as actions values(eventSource) as services by userIdentity.arn sourceIPAddress
| sort -count
```

Security value: high-volume listing and describing can indicate discovery before abuse.

## Security Group Changes

```spl
index=<configured-index> sourcetype=aws:cloudtrail
eventName IN ("AuthorizeSecurityGroupIngress","AuthorizeSecurityGroupEgress","RevokeSecurityGroupIngress","RevokeSecurityGroupEgress","CreateSecurityGroup","DeleteSecurityGroup")
| table _time eventName userIdentity.arn sourceIPAddress requestParameters.groupId requestParameters.groupName errorCode
| sort -_time
```

Security value: security group changes can expose services or modify network boundaries.

## S3 Bucket Policy or ACL Changes

```spl
index=<configured-index> sourcetype=aws:cloudtrail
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
- Confirm the event is logged in the expected account, region, and trail before escalating.
- Record why the activity was expected or suspicious; do not treat a query match as proof of compromise.
