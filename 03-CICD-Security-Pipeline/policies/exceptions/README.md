# Approved Checkov Exceptions

This register records deliberate policy exceptions for the CI/CD Security
Pipeline demonstration. Exceptions are limited to the specific resources
and checks listed below. No global Checkov suppression is configured.

## Exception review policy

Every exception must have:
- Check ID and affected resource
- Business or technical justification
- Risk assessment
- Compensating controls
- Owner and approval status
- Review date and expiry/review date
- Remediation or reconsideration plan

## Current exceptions

### 1. KMS account-root key administration

- Check IDs: CKV_AWS_109, CKV_AWS_111, CKV_AWS_356
- Resource: aws_iam_policy_document.artifacts_kms
- Status: Accepted for this demonstration
- Justification: Retains the standard account-root KMS key-administration
  recovery path. The policy is attached to one specific KMS key.
- Risk: The account-root principal is granted broad administrative
  permissions over this key. Compromise of the account's root identity
  could affect the key.
- Compensating controls: Root-user MFA, restricted root-user use,
  customer-managed key rotation, and account-level access governance.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration; not a production
  security exception approval.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Review whether a dedicated KMS administrator role
  and narrower key-use roles are appropriate before production adoption.

### 2. Artifact bucket event notifications

- Check ID: CKV2_AWS_62
- Resource: aws_s3_bucket.secure_artifacts
- Status: Accepted for this demonstration
- Justification: No event-driven consumer or automated object-processing
  workflow is included in the current project scope.
- Risk: Object events will not trigger automated downstream processing
  or notification from this bucket.
- Compensating controls: Pipeline execution and security checks are
  performed by the CI workflow.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Add event notifications if asynchronous artifact
  processing or event-driven monitoring becomes a requirement.

### 3. Artifact bucket cross-region replication

- Check ID: CKV_AWS_144
- Resource: aws_s3_bucket.secure_artifacts
- Status: Accepted for this demonstration
- Justification: The project demonstrates a single-region artifact
  storage design. Cross-region disaster recovery is outside current scope.
- Risk: A regional outage or regional data-loss event could affect
  artifact availability.
- Compensating controls: S3 versioning, lifecycle management, encryption,
  and public-access blocking.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Introduce cross-region replication and a destination
  bucket when a regional recovery objective is defined.

### 4. Access-log bucket event notifications

- Check ID: CKV2_AWS_62
- Resource: aws_s3_bucket.access_logs
- Status: Accepted for this demonstration
- Justification: No event-driven consumer is included for access-log
  objects in the current project scope.
- Risk: New access-log objects do not automatically trigger downstream
  processing or alerting.
- Compensating controls: The artifact bucket delivers server access logs
  to this separate destination bucket. Lifecycle retention is configured.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Add event notifications if automated log ingestion
  or alerting becomes a project requirement.

### 5. Access-log bucket cross-region replication

- Check ID: CKV_AWS_144
- Resource: aws_s3_bucket.access_logs
- Status: Accepted for this demonstration
- Justification: Cross-region log retention is outside the single-region
  demonstration scope and would introduce additional storage and transfer
  costs.
- Risk: Logs stored only in the configured region may be unavailable
  during a regional outage.
- Compensating controls: Separate log destination bucket, versioning,
  encryption, lifecycle retention, and public-access blocking.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Replicate logs to a separately governed destination
  when multi-region audit retention is required.

### 6. Access-log bucket SSE-KMS requirement

- Check ID: CKV_AWS_145
- Resource: aws_s3_bucket.access_logs
- Status: Accepted technical exception
- Justification: S3 server access log destination buckets require
  SSE-S3 encryption for this delivery configuration.
- Risk: The destination bucket does not use the artifact bucket's
  customer-managed KMS key.
- Compensating controls: SSE-S3 encryption, versioning, lifecycle
  retention, and public-access blocking.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Reassess if the log-delivery encryption requirements
  or supported delivery configuration change.

### 7. Access-log bucket self-logging

- Check ID: CKV_AWS_18
- Resource: aws_s3_bucket.access_logs
- Status: Accepted technical exception
- Justification: The access-log destination is not configured to log
  to itself. The artifact bucket delivers logs to this destination.
- Risk: Requests made directly to the destination bucket are not covered
  by a separate server access log destination in this design.
- Compensating controls: Restrictive bucket access, public-access
  blocking, versioning, encryption, and lifecycle retention.
- Owner: Project maintainer
- Approval: Self-reviewed for portfolio demonstration.
- Review date: 2026-12-04
- Review by: 2027-03-04
- Reconsideration: Add a separate third logging destination if audit
  requirements require access logging for this bucket.

---

These exceptions are specific to a learning and portfolio environment.
They are not blanket approval for production deployments.
