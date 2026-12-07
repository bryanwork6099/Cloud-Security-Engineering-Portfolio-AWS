# Project 05 — Cost and Security Considerations

## 1. Purpose

This document describes the cost drivers, security considerations, operational risks, and cost-control measures for Project 05 — Secure Logging and Centralized Visibility.

The objective is to design a centralized logging architecture that provides strong security controls while avoiding unnecessary AWS expenditure.

The architecture uses AWS Organizations, AWS CloudTrail, AWS Config, Amazon S3, AWS KMS, Amazon CloudWatch, Amazon SNS, IAM, and S3 cross-account replication.

**Implementation status:** Cost and security controls have been assessed during local architecture and Terraform preparation. The target archive account has not been activated for deployment, and no Project 05 archive infrastructure has been provisioned.

---

## 2. Cost Management Objectives

The project aims to:

1. Minimize unnecessary log ingestion and storage.
2. Avoid duplicate log collection.
3. Use lifecycle management where appropriate.
4. Apply retention based on security requirements.
5. Monitor AWS service usage.
6. Avoid unnecessary cross-region replication.
7. Keep existing working logging resources intact.
8. Separate testing costs from production requirements.
9. Monitor the additional storage and request costs introduced by S3 replication.

Cost optimization must not weaken essential security controls.

---

## 3. AWS Cost Components

The following services may generate costs after deployment.

| AWS service | Potential cost driver |
|---|---|
| Amazon S3 | Stored log volume, requests, replication, retrieval, and lifecycle operations |
| AWS KMS | Customer-managed key charges and API requests |
| AWS CloudTrail | Management events, data events, and additional event features |
| AWS Config | Configuration items, evaluations, and rule usage |
| Amazon CloudWatch Logs | Log ingestion, storage, and retrieval |
| Amazon CloudWatch | Custom metrics, alarms, dashboards, and API usage |
| Amazon SNS | Notification requests and delivery |
| VPC Flow Logs | Log ingestion and destination storage |
| AWS Organizations | Organization-wide service configuration and related service usage |

Actual costs depend on usage, region, service configuration, and current AWS pricing.

No fixed monthly cost is claimed in this document.

---

## 4. Amazon S3 Cost Considerations

S3 archive storage costs depend on:

- Total log volume.
- Storage class.
- Retention duration.
- Object count.
- PUT, GET, LIST, and replication requests.
- Lifecycle transitions.
- Retrieval operations.
- Number of retained object versions.

### Cost-Control Measures

- Store only required security logs.
- Avoid duplicate log delivery.
- Review log volume periodically.
- Use lifecycle policies only when compatible with retention requirements.
- Review storage class suitability.
- Avoid unnecessary frequent retrieval.
- Monitor archive growth.
- Review the volume of replicated AWS Config objects.

### Retention Trade-off

Longer retention improves historical investigation capability but increases storage costs.

The project currently selects a 30-day default Object Lock retention period in GOVERNANCE mode for testing.

This is a testing configuration, not a recommendation that all organizational security logs should be retained for only 30 days.

Final retention requirements must consider legal, regulatory, contractual, and organizational obligations.

---

## 5. S3 Object Lock Cost and Security Considerations

Object Lock provides additional protection for archived object versions.

### Security Benefits

- Protects retained object versions against ordinary deletion.
- Helps preserve investigation evidence.
- Adds protection against accidental deletion.
- Complements S3 Versioning.

### Cost and Operational Considerations

- Retained versions continue to consume storage.
- Object Lock does not eliminate storage charges.
- Expired or noncurrent versions may require separate lifecycle planning.
- Governance bypass permissions require careful restriction.
- Retention periods must be selected before large-scale archive delivery.
- Retention settings can complicate deletion, migration, and recovery procedures.

### Selected Configuration

| Setting | Value |
|---|---|
| Object Lock | Enabled on archive bucket |
| Retention | 30 days |
| Mode | GOVERNANCE |
| Purpose | Testing and validation |
| Staging bucket Object Lock | Not enabled |

The archive bucket has not yet been deployed.

The source AWS Config staging bucket intentionally does not use Object Lock. Replicated objects are protected by the destination archive bucket's retention configuration.

---

## 6. AWS KMS Cost and Security Considerations

The architecture uses dedicated customer-managed KMS keys for the archive and source Config staging bucket.

### Security Benefits

- Customer-controlled key policies.
- Centralized encryption administration.
- Key usage auditing.
- Restricted decryption permissions.
- Automatic key rotation.
- Separation of staging and archive encryption responsibilities.

### Cost Considerations

Potential costs include:

- Customer-managed key charges.
- Cryptographic API request charges.
- Additional key usage by AWS services.
- Operational overhead for key administration.

The architecture uses separate keys for:

- Source-account AWS Config staging encryption.
- Archive-account centralized log encryption.

S3 replication may invoke KMS operations to decrypt source objects and encrypt destination objects. These operations can contribute to KMS request charges.

### Cost-Control Measures

- Use dedicated keys for defined security purposes.
- Avoid unnecessary key creation.
- Avoid excessive cryptographic API operations.
- Review key usage periodically.
- Keep keys available while archived objects depend on them.
- Monitor unexpected KMS request growth.

### Key Management Risks

Disabling or deleting a KMS key can make encrypted logs inaccessible.

The archive and staging key configurations use a 30-day deletion waiting period and Terraform lifecycle protection.

These safeguards do not replace IAM and KMS key policy controls.

The archive key must remain available for as long as archived objects depend on it. The staging key must remain available while source objects or replication operations require it.

---

## 7. S3 Same-Region Cross-Account Replication

AWS Config uses a source-account staging bucket and same-region cross-account S3 replication to deliver objects into the archive account.

Both buckets are intended to be in:

`ap-southeast-1`

The replication destination is the centralized archive bucket.

This is **same-region replication**, not cross-region replication.

### Architecture

```text
AWS Config
    |
    v
Source-account staging S3 bucket
    |
    | S3 replication
    v
Archive-account S3 bucket
    |
    v
AWSLogs/<source-account-id>/Config/
```

### Security Benefits

- Separates initial AWS Config delivery from centralized archive storage.
- Keeps the final archive in a separate AWS account.
- Uses a dedicated S3 replication role.
- Limits replication to the intended Config prefix.
- Encrypts destination objects with the archive KMS key.
- Applies archive Object Lock retention to replicated objects.

### Cost Drivers

Same-region replication may introduce:

- Replication PUT request charges.
- Additional destination storage charges.
- KMS API request charges for source decryption and destination encryption.
- Additional request and monitoring activity.
- Storage costs for retained destination object versions.

Replication does not eliminate the storage cost of the source staging objects. The source and destination copies may both consume storage until a separately reviewed retention or lifecycle strategy is implemented.

Same-region replication avoids the inter-region data transfer component associated with cross-region replication, but it is not free. S3 requests, destination storage, KMS usage, and other applicable service charges may still apply.

Actual charges depend on the selected storage classes, request volume, object count, and current AWS pricing.

### Cost-Control Measures

- Replicate only the required Config prefix.
- Avoid creating unnecessary replication rules.
- Monitor the number and size of replicated objects.
- Review staging bucket retention separately from archive retention.
- Avoid deleting source objects before replication and recovery requirements are understood.
- Monitor replication failures and unexpected retry activity.
- Review destination storage growth.

### Replication Security Requirements

The replication role must have only the required source read, KMS decrypt, destination replication, and destination KMS encrypt permissions.

The destination bucket policy must restrict replication access to the approved role and Config archive prefix.

Delete marker replication is disabled in the current Terraform configuration.

The replication configuration is prepared locally but has not been deployed or tested.

---

## 8. CloudTrail Cost Considerations

CloudTrail provides AWS account activity visibility.

### Cost Drivers

- Management event configuration.
- Data event volume.
- Additional event features.
- Log storage.
- CloudTrail Insights, if enabled.

### Project Configuration Considerations

The project should enable the management event coverage required for security monitoring.

S3 object-level data events should be enabled only for the required archive resources and operations.

Data events can generate substantial additional volume and charges.

CloudTrail is intended to deliver directly to the centralized archive.

### Cost-Control Measures

- Avoid enabling unnecessary data event selectors.
- Scope S3 data events to the archive bucket where appropriate.
- Review event volume.
- Avoid duplicate trails collecting identical event coverage without a clear requirement.
- Review CloudTrail configuration periodically.

The existing source account did not have a configured CloudTrail trail or CloudTrail Lake event data store during the initial discovery.

The intended centralized CloudTrail delivery has not been deployed or validated.

---

## 9. AWS Config Cost Considerations

AWS Config provides resource configuration history and compliance visibility.

Potential cost drivers include:

- Configuration items recorded.
- Resource types monitored.
- Configuration rule evaluations.
- Conformance packs and additional features.
- S3 staging storage and requests.
- S3 replication requests and destination storage.
- KMS operations for staging and archive encryption.

### Project Configuration

The intended workflow is:

1. AWS Config records supported resource configuration.
2. AWS Config delivers objects to the source-account staging bucket.
3. S3 replicates the required Config prefix to the archive account.
4. Replicated objects use the archive KMS key and archive retention controls.

The source staging bucket does not use Object Lock. The destination archive bucket does.

### Cost-Control Measures

- Select required resource types.
- Avoid unnecessary rule deployments.
- Review recorded resource volume.
- Avoid duplicate configuration recorders.
- Monitor configuration item and evaluation usage.
- Monitor staging and archive storage growth.
- Review replication request and KMS usage.

The source account had no configuration recorder or delivery channel in `ap-southeast-1` during initial discovery.

The Project 05 recorder, staging bucket, KMS key, delivery channel, and replication configuration are planned, not deployed.

---

## 10. CloudWatch Cost Considerations

CloudWatch costs may include:

- Log ingestion.
- Log storage.
- Custom metrics.
- Alarm usage.
- Dashboards.
- Log queries and retrieval.

### Existing Source Resource

The source account already has this Flow Logs log group:

```text
/aws/vpc/cloud-security-portfolio-dev/flow-logs
```

Its observed configuration during initial discovery:

| Setting | Value |
|---|---|
| Log class | STANDARD |
| Retention | 14 days |
| Stored bytes | Approximately 35.7 MB |
| KMS encryption | No customer-managed KMS key configured |

This existing resource is outside the new Project 05 archive deployment and should remain unchanged unless a separate approved change is made.

### Cost-Control Measures

- Retain logs only as long as operationally required.
- Avoid duplicate ingestion.
- Use metric filters only for required detections.
- Avoid excessive custom metrics.
- Review alarm count and evaluation frequency.
- Monitor ingestion and storage growth.
- Review log query and retrieval activity.

---

## 11. VPC Flow Logs Cost Considerations

The Project 02 VPC already has two active Flow Logs destinations.

| Flow Log | Destination | Status |
|---|---|---|
| `<EXISTING_FLOW_LOG_S3>` | Existing S3 bucket | ACTIVE |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | Existing CloudWatch Logs group | ACTIVE |

Both existing destinations must be preserved during Project 05 preparation.

### Centralization Strategy

After the archive account becomes operational:

1. Create and validate the centralized archive destination.
2. Configure the intended Flow Logs delivery.
3. Confirm that expected objects are arriving.
4. Validate encryption and archive access controls.
5. Compare the new delivery against the existing S3 destination.
6. Decide whether the existing S3 destination can be retired through a separate approved change.

The existing CloudWatch Logs destination should remain untouched.

Creating duplicate Flow Logs destinations without a clear requirement may increase ingestion, storage, and operational costs.

Do not remove existing destinations until the new delivery path has been independently validated and a separate change has been approved.

---

## 12. Cross-Region Replication

Cross-region replication is disabled in the current design.

Terraform variable:

```hcl
enable_cross_region_replication = false
```

### Reason

Cross-region replication introduces additional considerations:

- Additional destination-region storage charges.
- Replication request charges.
- Potential inter-region data transfer charges.
- KMS key configuration in the destination region.
- Replication permissions.
- Retention consistency.
- Additional operational complexity.

Replication may improve resilience and geographic separation, but it is not required for the current testing scope.

It can be evaluated separately when the archive architecture is operational and a recovery requirement has been established.

**Important distinction:** The disabled cross-region replication setting does not disable the planned same-region, cross-account replication used for AWS Config staging delivery. These are separate replication designs.

---

## 13. Security Risk Assessment

| Risk | Potential impact | Mitigation |
|---|---|---|
| Unauthorized archive access | Exposure of security logs | Least-privilege IAM and bucket policies |
| Premature log deletion | Loss of investigation evidence | Versioning and Object Lock |
| Governance bypass misuse | Reduced retention protection | Restrict bypass permissions |
| KMS key compromise | Unauthorized data access | Restricted key policy and monitoring |
| KMS key deletion | Loss of log accessibility | Key deletion controls and review |
| Logging delivery failure | Reduced security visibility | Delivery monitoring and alarms |
| S3 replication failure | Missing centralized Config objects | Replication status monitoring and validation |
| Duplicate log collection | Higher cost and operational complexity | Resource discovery and controlled migration |
| Excessive log retention | Increased storage costs | Approved retention and lifecycle policies |
| Incorrect cross-account trust | Unauthorized role assumption | Dedicated ExternalIds and restricted trust |
| Excessive deployment permissions | Increased administrative risk | Dedicated deployment roles and scoped policies |
| Missing data events | Incomplete object-level audit trail | Explicit CloudTrail data event configuration |
| Staging bucket compromise | Exposure or modification of intermediate Config objects | Restricted bucket policy, encryption, versioning, and IAM controls |
| Replication role compromise | Unauthorized destination writes | Restrict role permissions to approved source and destination prefixes |
| Archive key unavailability | Inability to decrypt archived logs | Key lifecycle protection, access controls, and monitoring |

---

## 14. Security and Cost Trade-offs

Security and cost requirements must be considered together.

| Design decision | Security benefit | Cost or operational impact |
|---|---|---|
| S3 Versioning | Recovery of previous versions | Additional storage |
| S3 Object Lock | Retention protection | Retained storage and administration |
| SSE-KMS | Controlled encryption | KMS key and request charges |
| S3 same-region replication | Separate-account archive copy | Replication requests, destination storage, and KMS usage |
| CloudTrail data events | Object-level activity visibility | Additional event charges |
| AWS Config | Configuration history | Recording and evaluation charges |
| CloudWatch alarms | Faster detection | Alarm and metric charges |
| SNS alerts | Notification delivery | Messaging charges |
| Cross-region replication | Additional geographic resilience | Additional storage, requests, and possible transfer charges |

The project prioritizes essential security controls while deferring optional services that are not currently required.

---

## 15. Cost Monitoring and Review

After deployment, review the following:

- AWS Cost Explorer.
- AWS Budgets.
- S3 staging storage growth.
- S3 archive storage growth.
- S3 replication request volume and failures.
- KMS key and request usage.
- CloudTrail event volume.
- AWS Config configuration items.
- CloudWatch ingestion and storage.
- Custom metric and alarm usage.
- SNS notification volume.

A periodic review should identify unexpected usage increases and unnecessary resources.

For testing, review costs after each major deployment phase rather than waiting until the end of the project.

Where possible, use cost allocation tags consistently. The Terraform resources use Project 05 tags to support resource identification and cost review.

No live Project 05 cost validation has been completed because deployment remains deferred.

---

## 16. Existing Resources That Must Be Preserved

The following resources were identified during discovery and must not be modified as part of local Project 05 preparation:

- Existing S3 buckets in the source account.
- Existing Terraform state bucket.
- Existing Project 02 VPC.
- Existing S3 Flow Logs destination.
- Existing CloudWatch Flow Logs destination.
- Existing CloudWatch Flow Logs log group.
- Existing Project 01 cross-account audit role.
- Existing logging configurations not explicitly included in an approved Project 05 deployment.

Any future migration or cleanup must be a separate, explicitly approved operation.

---

## 17. Current Implementation Status

| Item | Status |
|---|---|
| Cost drivers identified | Documented |
| S3 cost considerations | Documented |
| Object Lock trade-offs | Documented |
| KMS cost considerations | Documented |
| CloudTrail cost considerations | Documented |
| AWS Config cost considerations | Documented |
| Config staging and replication costs | Documented |
| CloudWatch cost considerations | Documented |
| Flow Logs duplication review | Completed during discovery |
| Same-region cross-account replication | Terraform configuration prepared; deployment pending |
| Cross-region replication | Disabled |
| AWS Budgets configuration | Not deployed for Project 05 |
| Live cost validation | Pending |
| Post-deployment cost review | Pending |

---

## 18. Completion Criteria

Cost and security considerations will be considered validated after:

- The archive infrastructure is deployed.
- Actual service usage is measured.
- Staging and archive storage growth is reviewed.
- Replication request volume and failures are reviewed.
- KMS usage is reviewed.
- CloudTrail event volume is assessed.
- AWS Config recording and evaluation costs are reviewed.
- CloudWatch ingestion and alarm usage are reviewed.
- Duplicate logging is avoided.
- Retention settings are verified.
- Cost-control decisions are documented.

**Current status:** Cost and security assessment documented. Live cost validation remains deferred pending target-account activation and Project 05 deployment.