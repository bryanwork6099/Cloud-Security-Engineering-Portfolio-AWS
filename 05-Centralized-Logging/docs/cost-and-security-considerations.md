# Project 05 — Cost and Security Considerations

## 1. Purpose

This document describes the cost drivers, security considerations, operational risks, and cost-control measures for Project 05 — Secure Logging and Centralized Visibility.

The objective is to design a centralized logging architecture that provides strong security controls while avoiding unnecessary AWS expenditure.

The architecture uses AWS Organizations, AWS CloudTrail, AWS Config, Amazon S3, AWS KMS, Amazon CloudWatch, Amazon SNS, and IAM.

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

Cost optimization must not weaken essential security controls.

---

## 3. AWS Cost Components

The following services may generate costs after deployment.

| AWS service | Potential cost driver |
|---|---|
| Amazon S3 | Stored log volume, requests, retrieval, and lifecycle operations |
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
- PUT, GET, and LIST requests.
- Lifecycle transitions.
- Retrieval operations.

### Cost-Control Measures

- Store only required security logs.
- Avoid duplicate log delivery.
- Review log volume periodically.
- Use lifecycle policies only when compatible with retention requirements.
- Review storage class suitability.
- Avoid unnecessary frequent retrieval.
- Monitor archive growth.

### Retention Trade-off

Longer retention improves historical investigation capability but increases storage costs.

The project currently selects a 30-day default Object Lock retention period in GOVERNANCE mode for testing.

This is a testing configuration, not a recommendation that all organizational security logs should be retained for only 30 days.

Final retention requirements must consider legal, regulatory, contractual, and organizational obligations.

---

## 5. Object Lock Cost and Security Considerations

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

### Selected Configuration

| Setting | Value |
|---|---|
| Object Lock | Enabled |
| Retention | 30 days |
| Mode | GOVERNANCE |
| Purpose | Testing and validation |

The archive bucket has not yet been deployed.

---

## 6. AWS KMS Cost and Security Considerations

The archive design uses a customer-managed KMS key.

### Security Benefits

- Customer-controlled key policy.
- Centralized encryption administration.
- Key usage auditing.
- Restricted decryption permissions.
- Automatic key rotation.

### Cost Considerations

Potential costs include:

- Customer-managed key charges.
- Cryptographic API request charges.
- Additional key usage by AWS services.
- Operational overhead for key administration.

### Cost-Control Measures

- Use one dedicated archive key where appropriate.
- Avoid unnecessary key creation.
- Avoid excessive cryptographic API operations.
- Review key usage periodically.
- Keep the key available while archived objects depend on it.

### Key Management Risks

Disabling or deleting the KMS key can make archived logs inaccessible.

The key deletion window is configured in Terraform with a 30-day waiting period, and the key resource has a Terraform lifecycle protection setting.

These safeguards do not replace IAM and KMS key policy controls.

---

## 7. CloudTrail Cost Considerations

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

### Cost-Control Measures

- Avoid enabling unnecessary data event selectors.
- Scope S3 data events to the archive bucket.
- Review event volume.
- Avoid duplicate trails collecting identical event coverage without a clear requirement.
- Review CloudTrail configuration periodically.

The existing source account did not have a configured CloudTrail trail or CloudTrail Lake event data store during the initial discovery.

---

## 8. AWS Config Cost Considerations

AWS Config provides resource configuration history and compliance visibility.

Potential cost drivers include:

- Configuration items recorded.
- Resource types monitored.
- Configuration rule evaluations.
- Conformance packs and additional features.

### Cost-Control Measures

- Select required resource types.
- Avoid unnecessary rule deployments.
- Review recorded resource volume.
- Avoid duplicate configuration recorders.
- Monitor configuration item and evaluation usage.

The source account had no configuration recorder or delivery channel in `ap-southeast-1` during initial discovery.

The Project 05 recorder and delivery channel are planned, not deployed.

---

## 9. CloudWatch Cost Considerations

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

---

## 10. VPC Flow Logs Cost Considerations

The Project 02 VPC already has two active Flow Logs destinations.

| Flow Log | Destination | Status |
|---|---|---|
| `fl-0a3868dfdbcdc7d76` | Existing S3 bucket | ACTIVE |
| `fl-06f3bb9fcfffdda86` | Existing CloudWatch Logs group | ACTIVE |

Both existing destinations must be preserved during Project 05 preparation.

### Centralization Strategy

After the archive account becomes operational:

1. Create the centralized archive destination.
2. Configure and validate delivery.
3. Confirm that expected objects are arriving.
4. Compare the new delivery against the existing S3 destination.
5. Decide whether the existing S3 destination can be retired through a separate approved change.

The existing CloudWatch Logs destination should remain untouched.

Creating duplicate Flow Logs destinations without a clear requirement may increase costs and complicate operations.

---

## 11. Cross-Region Replication

Cross-region replication is disabled in the current design.

Terraform variable:

```hcl
enable_cross_region_replication = false
```

### Reason

Cross-region replication introduces additional considerations:

- Additional storage charges.
- Replication request charges.
- KMS key configuration in the destination region.
- Replication permissions.
- Retention consistency.
- Additional operational complexity.

Replication may improve resilience and geographic separation, but it is not required for the current testing scope.

It can be evaluated separately when the archive architecture is operational and a recovery requirement has been established.

---

## 12. Security Risk Assessment

| Risk | Potential impact | Mitigation |
|---|---|---|
| Unauthorized archive access | Exposure of security logs | Least-privilege IAM and bucket policies |
| Premature log deletion | Loss of investigation evidence | Versioning and Object Lock |
| Governance bypass misuse | Reduced retention protection | Restrict bypass permissions |
| KMS key compromise | Unauthorized data access | Restricted key policy and monitoring |
| KMS key deletion | Loss of log accessibility | Key deletion controls and review |
| Logging delivery failure | Reduced security visibility | Delivery monitoring and alarms |
| Duplicate log collection | Higher cost and operational complexity | Resource discovery and controlled migration |
| Excessive log retention | Increased storage costs | Approved retention and lifecycle policies |
| Incorrect cross-account trust | Unauthorized role assumption | Dedicated ExternalId and restricted trust |
| Excessive deployment permissions | Increased administrative risk | Dedicated deployment roles and scoped policies |
| Missing data events | Incomplete object-level audit trail | Explicit CloudTrail data event configuration |

---

## 13. Security and Cost Trade-offs

Security and cost requirements must be considered together.

| Design decision | Security benefit | Cost or operational impact |
|---|---|---|
| S3 Versioning | Recovery of previous versions | Additional storage |
| S3 Object Lock | Retention protection | Retained storage and administration |
| SSE-KMS | Controlled encryption | KMS key and request charges |
| CloudTrail data events | Object-level activity visibility | Additional event charges |
| AWS Config | Configuration history | Recording and evaluation charges |
| CloudWatch alarms | Faster detection | Alarm and metric charges |
| SNS alerts | Notification delivery | Messaging charges |
| Cross-region replication | Additional resilience | Additional storage and request charges |

The project prioritizes essential security controls while deferring optional services that are not currently required.

---

## 14. Cost Monitoring and Review

After deployment, review the following:

- AWS Cost Explorer.
- AWS Budgets.
- S3 storage growth.
- KMS key and request usage.
- CloudTrail event volume.
- AWS Config configuration items.
- CloudWatch ingestion and storage.
- Custom metric and alarm usage.
- SNS notification volume.

A periodic review should identify unexpected usage increases and unnecessary resources.

For testing, review costs after each major deployment phase rather than waiting until the end of the project.

---

## 15. Existing Resources That Must Be Preserved

The following resources were identified during discovery and must not be modified as part of local Project 05 preparation:

- Existing S3 buckets in the source account.
- Existing Terraform state bucket.
- Existing Project 02 VPC.
- Existing S3 Flow Logs destination.
- Existing CloudWatch Flow Logs destination.
- Existing CloudWatch Flow Logs log group.
- Existing Project 01 cross-account audit role.

Any future migration or cleanup must be a separate, explicitly approved operation.

---

## 16. Current Implementation Status

| Item | Status |
|---|---|
| Cost drivers identified | Documented |
| S3 cost considerations | Documented |
| Object Lock trade-offs | Documented |
| KMS cost considerations | Documented |
| CloudTrail cost considerations | Documented |
| AWS Config cost considerations | Documented |
| CloudWatch cost considerations | Documented |
| Flow Logs duplication review | Completed during discovery |
| Cross-region replication | Disabled |
| AWS Budgets configuration | Not deployed for Project 05 |
| Live cost validation | Pending |
| Post-deployment cost review | Pending |

---

## 17. Completion Criteria

Cost and security considerations will be considered validated after:

- The archive infrastructure is deployed.
- Actual service usage is measured.
- Storage growth is reviewed.
- KMS usage is reviewed.
- CloudTrail event volume is assessed.
- AWS Config recording costs are reviewed.
- CloudWatch ingestion and alarm usage are reviewed.
- Duplicate logging is avoided.
- Retention settings are verified.
- Cost-control decisions are documented.

**Current status:** Cost and security assessment documented. Live cost validation remains deferred pending target-account activation and Project 05 deployment.