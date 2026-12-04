# Validation Report — Cloud Security Audit

## 1. Purpose

This report documents the execution results of the initial Prowler assessment and the independent AWS CLI validation of selected security findings.

The objective is to confirm selected configuration observations without modifying AWS resources.

## 2. Assessment Environment

| Attribute | Value |
|---|---|
| Assessment Date | 4 December 2026 |
| AWS Region | ap-southeast-1 |
| Assessment Tool | Prowler 5.53.0 |
| Runtime | Docker |
| AWS Access Method | AWS CLI assumed role profile |
| IAM Role | ProwlerAuditRole |
| Assessment Mode | Read-only |
| Remediation | Not performed |

## 3. Prowler Execution

Prowler completed the assessment and generated CSV, HTML, and OCSF JSON reports.

### Execution Results

| Metric | Result |
|---|---:|
| Checks executed | 677 |
| CSV records | 3,110 |
| PASS | 2,305 |
| FAIL | 799 |
| MANUAL | 6 |
| Failed check groups | 146 |

### Failed Results by Severity

| Severity | Count |
|---|---:|
| Critical | 3 |
| High | 336 |
| Medium | 284 |
| Low | 176 |
| **Total** | **799** |

### Execution Status Note

The scanner reported that the scan completed and generated its report files. However, the Docker process returned a non-zero exit code.

The exact cause of this process exit status has not yet been established. Therefore, report generation and check completion are documented separately from the container process exit status.

## 4. Independent AWS CLI Validation

Selected findings were independently checked using the `prowler-audit` AWS CLI profile.

All commands below are read-only.

### 4.1 EBS Default Encryption

Command:

```powershell
aws ec2 get-ebs-encryption-by-default `
    --region ap-southeast-1 `
    --profile prowler-audit
```

Observed result:

```json
{
  "EbsEncryptionByDefault": false
}
```

**Result:** Confirmed.

EBS default encryption was disabled in the selected Region at the time of validation.

**Recommendation:** Evaluate enabling EBS encryption by default and selecting an approved KMS key where required.

### 4.2 GuardDuty Detector

Command:

```powershell
aws guardduty list-detectors `
    --region ap-southeast-1 `
    --profile prowler-audit
```

Observed result:

```json
{
  "DetectorIds": []
}
```

**Result:** Confirmed for the selected Region.

No GuardDuty detector was returned.

**Recommendation:** Evaluate enabling GuardDuty in relevant AWS Regions and accounts.

### 4.3 CloudTrail Trails

Command:

```powershell
aws cloudtrail describe-trails `
    --no-include-shadow-trails `
    --region ap-southeast-1 `
    --profile prowler-audit `
    --output json
```

Observed result:

```json
{
  "trailList": []
}
```

**Result:** Confirmed for the selected Region.

No CloudTrail trail was returned by this command.

**Recommendation:** Evaluate a multi-Region CloudTrail configuration with protected centralized log storage.

### 4.4 Network ACL Ingress Rules

Command:

```powershell
aws ec2 describe-network-acls `
    --network-acl-ids <validated-network-acl-id> `
    --region ap-southeast-1 `
    --profile prowler-audit `
    --query "NetworkAcls[0].Entries[*].{Rule:RuleNumber,Egress:Egress,Protocol:Protocol,Action:RuleAction,CIDR:CidrBlock,FromPort:PortRange.From,ToPort:PortRange.To}" `
    --output table
```

Observed configuration:

- Ingress rule allowed all IPv4 sources.
- The rule allowed all protocols.
- Egress rule also allowed all IPv4 sources and protocols.

**Result:** Confirmed configuration.

This is an unrestricted network ACL configuration. It does not independently prove Internet reachability or workload exposure.

**Recommendation:** Review subnet requirements, routing, and security group controls before applying narrower network ACL rules.

### 4.5 Account-Level EC2 Metadata Defaults

Command:

```powershell
aws ec2 get-instance-metadata-defaults `
    --region ap-southeast-1 `
    --profile prowler-audit `
    --output json
```

Observed result:

```json
{
  "AccountLevel": {
    "ManagedBy": "account"
  }
}
```

**Result:** The returned account-level metadata defaults did not explicitly show an IMDSv2-required setting.

**Recommendation:** Evaluate setting account-level defaults to require IMDSv2 after workload compatibility testing.

### 4.6 Existing EC2 Instance Metadata Configuration

Command:

```powershell
aws ec2 describe-instances `
    --region ap-southeast-1 `
    --profile prowler-audit `
    --query "Reservations[].Instances[].{InstanceId:InstanceId,State:State.Name,IMDSv2:MetadataOptions.HttpTokens,MetadataEndpoint:MetadataOptions.HttpEndpoint,HopLimit:MetadataOptions.HttpPutResponseHopLimit}" `
    --output table
```

Observed result:

Both inspected running EC2 instances had:

- `HttpTokens = required`
- Metadata endpoint enabled
- Metadata response hop limit of 1

**Result:** Existing inspected instances already required IMDSv2.

The account-level default finding therefore concerns the default applied to future instance launches, not proof that the inspected instances accepted IMDSv1.

## 5. Validation Summary

| Control | Validation Result |
|---|---|
| EBS default encryption | Confirmed disabled |
| GuardDuty | No detector returned |
| CloudTrail | No trail returned |
| Network ACL ingress | Unrestricted IPv4 ingress rule confirmed |
| Account-level IMDSv2 default | IMDSv2-required default not explicitly shown |
| Existing EC2 IMDSv2 | Both inspected instances required IMDSv2 |

## 6. Change and Safety Verification

The assessment and documented validation were performed without remediation.

No AWS configuration changes were intentionally made during these activities.

The following were not enabled as part of this project:

- Prowler automatic remediation.
- Security Hub integration.
- AWS Config onboarding.
- External report upload.

## 7. Evidence Integrity

The public evidence consists of:

- Sanitized findings register.
- Aggregate assessment summary.
- Technical documentation.
- Validation observations.

Raw reports are excluded from public version control because they may contain account, resource, and identity information.

## 8. Limitations

- Validation is limited to the selected Region and inspected resources.
- The commands validate configuration state at the time of execution.
- No penetration test or exploit validation was performed.
- Some Prowler findings remain unvalidated independently.
- The Docker non-zero exit status remains unexplained.
- Results should be reassessed after configuration changes.