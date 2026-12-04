# Security Findings Matrix — Cloud Security Audit

## 1. Purpose

This document summarizes the security findings identified during the initial Prowler assessment.

It maps security observations to their potential risks, recommended actions, and validation status.

The findings are not automatically proof of exploitation or security incidents. Each requires appropriate technical and business-context review before remediation.

## 2. Assessment Summary

| Metric | Result |
|---|---:|
| Prowler checks executed | 677 |
| CSV records | 3,110 |
| PASS | 2,305 |
| FAIL | 799 |
| MANUAL | 6 |
| Distinct failed check groups | 146 |

### Failed Findings by Severity

| Severity | Count |
|---|---:|
| Critical | 3 |
| High | 336 |
| Medium | 284 |
| Low | 176 |

## 3. Critical Findings

| Security Domain | Finding | Risk | Recommended Action |
|---|---|---|---|
| IAM | Administrative permissions attached to an IAM policy | Broad permissions increase the impact of credential compromise or misuse. | Review administrative policy usage and replace broad permissions with task-specific policies where feasible. |
| IAM | Root hardware MFA control not satisfied | Root account protection does not meet the hardware-MFA requirement evaluated by the check. | Review root MFA configuration and consider hardware MFA for stronger protection. |
| IAM | AdministratorAccess policy attached to an IAM user | Direct administrative access increases the potential impact of account compromise. | Review the user's administrative requirement and migrate to role-based, least-privilege access where appropriate. |

**Important:** The root MFA finding concerns the hardware-MFA requirement. It does not establish that root has no MFA configured.

## 4. High-Priority Findings

| Service | Finding | Potential Risk | Recommended Action |
|---|---|---|---|
| IAM | Cross-service confused deputy prevention | Insufficient trust-policy conditions may permit unintended service-role assumption. | Review each service role and apply appropriate service principals, source account, and source ARN restrictions. |
| IAM | User MFA posture | Accounts without the expected MFA protection have increased credential-compromise risk. | Review access requirements and strengthen MFA coverage according to organizational policy. |
| CloudWatch | Log data protection policy not configured | Sensitive values in logs may remain visible instead of being detected and masked. | Apply appropriate CloudWatch Logs data protection policies to relevant log groups. |
| ECS | Container root filesystem is writable | A compromised container may modify its filesystem, increasing persistence and tampering opportunities. | Enable read-only root filesystems and provide explicit writable volumes only where needed. |
| ECS | Container logging not configured | Application activity may be difficult to investigate without centralized container logs. | Configure an appropriate logging driver and protected log destination. |
| EC2 | Network ACL permits unrestricted ingress | The network ACL allows all IPv4 sources and protocols at the evaluated rule. | Review subnet requirements and implement narrower ingress rules. Validate security groups and routing before determining actual exposure. |
| CloudFront | Default root object not configured | Requests to the distribution root may not resolve to the intended application entry point. | Configure an appropriate default root object where the distribution serves a website. |
| CloudFront | S3 origin references a non-existent bucket | A dangling origin may create availability and configuration risks, including potential bucket-recreation concerns depending on ownership and origin controls. | Remove or correct the stale origin and ensure S3 access is restricted to the intended distribution using OAC or OAI where applicable. |
| GuardDuty | Detector not enabled | Threat detection coverage is absent in the assessed Region. | Evaluate enabling GuardDuty in relevant Regions and accounts. |
| CloudTrail | No multi-Region trail identified | Centralized API activity auditing and investigation coverage may be incomplete. | Configure an appropriately protected multi-Region trail and central log storage. |
| EC2 | Account-level IMDSv2 default not explicitly enforced | Future instances may not inherit an IMDSv2-required default. | Evaluate enforcing IMDSv2 as the account default after compatibility testing. |
| EC2 | EBS default encryption disabled | Newly created EBS volumes may not receive the intended default encryption setting. | Enable EBS encryption by default and evaluate the use of an approved KMS key. |
| Secrets Manager | Automatic secret rotation not enabled | Long-lived secrets may remain valid longer than intended. | Establish rotation schedules and validate application compatibility. |
| RDS | No AWS Backup plan protection identified | Recovery-point coverage through AWS Backup may be incomplete. | Review backup requirements and protect relevant databases with an appropriate backup plan. |
| SageMaker | Broad SageMaker managed permissions attached | Excessive permissions may increase the impact of role compromise. | Review the role's required actions and scope permissions, including `iam:PassRole`. |
| S3 | Cross-account access detected | A bucket policy may grant access beyond the intended account boundary. | Validate the business requirement and restrict access to approved principals and conditions. |

## 5. Other Findings Requiring Context

Some checks identify configuration conditions that are not automatically security vulnerabilities.

| Finding | Interpretation | Recommended Review |
|---|---|---|
| EBS volume snapshots not identified | A recovery-point gap may exist. This is not inherently a security vulnerability. | Review snapshot and backup requirements. |
| Security Hub not enabled | Centralized security posture management may be absent. | Determine whether Security Hub is required for the account's operating model. |
| AWS Config organization aggregation not configured | Organization-wide configuration aggregation may not apply to a standalone account. | Confirm account and organization architecture. |
| Delegated administrator checks failed | These checks may not apply where AWS Organizations is not configured for the relevant service. | Verify organizational requirements before remediation. |
| Subnet public IP assignment default | A subnet-level setting may require review. | Validate workload architecture and public exposure requirements. |

## 6. Independently Validated Findings

The following observations were checked using AWS CLI in `ap-southeast-1`.

| Finding | Validation Observation | Status |
|---|---|---|
| EBS default encryption | `EbsEncryptionByDefault` returned `false`. | Confirmed |
| GuardDuty | No detector IDs returned. | Confirmed for selected Region |
| CloudTrail | No trails returned by `describe-trails`. | Confirmed for selected Region |
| Network ACL ingress | Rule allowed all IPv4 sources and protocols. | Confirmed configuration |
| Account-level IMDSv2 default | Account-level metadata defaults did not explicitly show an IMDSv2-required setting. | Confirmed configuration observation |
| Existing EC2 IMDSv2 | Both inspected running instances had `HttpTokens=required`. | Existing instances protected by this setting |

The network ACL result does not independently establish that a workload is reachable from the Internet. Security groups, routes, subnet associations, and other controls must also be considered.

## 7. Remediation Prioritization

Recommended review order:

1. **Critical:** Review administrative IAM permissions and root account protection.
2. **High:** Investigate IAM trust relationships and account access controls.
3. **High:** Review unrestricted network ACL rules and CloudFront origin configuration.
4. **High:** Improve audit logging and threat detection coverage.
5. **High:** Review encryption defaults, container hardening, and secret rotation.
6. **Medium and Low:** Review remaining findings according to asset criticality, exposure, and business impact.

This order is a suggested investigation sequence, not an automated remediation plan.

## 8. Assessment Limitations

- The findings represent a point-in-time assessment.
- The assessment covers the selected AWS Region, not necessarily the entire AWS account across all Regions.
- Some controls require manual validation.
- A failed check does not prove exploitation.
- A missing AWS Backup plan does not prove that native RDS automated backups are absent.
- Cross-account access is not inherently insecure.
- Missing CloudWatch data protection policies do not prove that sensitive data exists in logs.
- Compliance-oriented results are not compliance certification.

## 9. Evidence

The sanitized findings register is maintained at:

`evidence/cli/run-20261204-154726/sanitized-findings-register.csv`

The assessment summary is maintained at:

`evidence/cli/run-20261204-154726/audit-summary.json`

Raw Prowler reports are retained locally and excluded from public version control.