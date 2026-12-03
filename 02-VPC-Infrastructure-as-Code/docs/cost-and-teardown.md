# AWS Cost Analysis and Teardown Plan

## 1. Purpose

This document identifies the primary cost components of the AWS VPC Infrastructure as Code project and defines a safe teardown approach.

The environment is a deployed development and portfolio lab. Resources are intentionally retained until documentation, evidence collection, and GitHub publication are complete.

## 2. Cost considerations

AWS charges vary by region, resource usage, data transfer, storage consumption, and service configuration.

The following resources may generate ongoing charges.

| Resource | Cost consideration |
|---|---|
| NAT Gateway A | Hourly charge and data processing |
| NAT Gateway B | Hourly charge and data processing |
| NAT Gateway Elastic IPs | Public IPv4 address charges may apply |
| Application Load Balancer | Hourly and LCU charges |
| EC2 App A | Instance runtime and EBS storage |
| EC2 App B | Instance runtime and EBS storage |
| RDS PostgreSQL | Database instance runtime and storage |
| RDS backups | Backup storage beyond applicable allowances |
| RDS snapshots | Snapshot storage after retention or teardown |
| CloudWatch Logs | Ingestion and retained log storage |
| S3 Flow Logs | Storage and request charges |
| Internet data transfer | Applicable data transfer charges |

The S3 Gateway VPC endpoint has no hourly endpoint charge or data processing charge.

## 3. Cost optimization considerations

Potential future cost optimizations include:

- Review NAT Gateway data processing and traffic patterns.
- Evaluate whether both NAT Gateways are required for a future non-production environment.
- Consider whether the ALB must remain deployed continuously.
- Review EC2 instance runtime and sizing.
- Review RDS instance sizing and storage consumption.
- Review CloudWatch Logs ingestion and retention.
- Review S3 lifecycle configuration and stored Flow Log volume.
- Evaluate interface VPC endpoint costs against NAT Gateway traffic costs.

Do not remove the second NAT Gateway without considering the Availability Zone resilience and routing implications.

Do not disable security controls merely to reduce costs.

## 4. Current resource retention policy

The deployed environment must remain available until:

1. All implementation documentation is complete.
2. CLI evidence is collected and sanitized.
3. Required screenshots are captured.
4. Repository security checks pass.
5. Project files are committed and pushed.
6. GitHub publication is verified.

No Terraform destroy or manual AWS resource deletion should occur before explicit approval.

## 5. Teardown prerequisites

Before any teardown:

- Confirm GitHub publication is complete.
- Confirm required evidence is preserved locally and remotely.
- Review Terraform state and resource dependencies.
- Confirm the correct AWS account and region.
- Confirm the dedicated project VPC is selected.
- Verify that existing EKS and default VPC infrastructure will not be affected.
- Review RDS deletion protection.
- Decide whether a final database snapshot must be retained.
- Review snapshot storage costs and retention requirements.
- Review NAT Gateway, Elastic IP, ALB, EC2, and log resource dependencies.

## 6. RDS-specific teardown precautions

The RDS instance has deletion protection enabled.

A future teardown requires a deliberate decision about:

- Disabling deletion protection.
- Creating or retaining a final snapshot.
- Retaining or deleting automated backups.
- Retaining or deleting Secrets Manager credentials.
- Snapshot storage and ongoing charges.

The configured final snapshot identifier is:

`cloud-security-portfolio-dev-postgres-final`

Do not disable deletion protection or delete the database as part of routine documentation work.

## 7. Terraform teardown workflow

A future teardown must be performed only after explicit approval.

The intended workflow is:

1. Inspect the active Terraform workspace and state.
2. Confirm the AWS account and region.
3. Inspect the Terraform plan.
4. Identify all resources proposed for deletion.
5. Confirm no unrelated or shared resources are included.
6. Review RDS deletion protection and snapshot handling.
7. Obtain explicit approval.
8. Execute the approved teardown.
9. Verify remaining AWS resources and billing implications.

Do not execute `terraform destroy` without a complete review and explicit approval.

## 8. Post-teardown verification

After an approved teardown:

- Confirm the dedicated VPC resources are removed as intended.
- Confirm NAT Gateways and allocated Elastic IPs are released.
- Confirm the ALB and target group are removed.
- Confirm EC2 instances and attached EBS volumes are handled as intended.
- Confirm RDS snapshots and backups are accounted for.
- Confirm CloudWatch log groups and S3 Flow Log objects are retained or removed according to the approved retention decision.
- Confirm Secrets Manager secrets are handled according to the approved policy.
- Confirm unrelated VPCs and existing EKS resources remain untouched.
- Review AWS Billing and Cost Explorer for residual charges.

## 9. Conclusion

The project demonstrates a multi-AZ AWS network architecture with private compute, isolated database infrastructure, traffic monitoring, and Terraform-based management.

Cost awareness and controlled teardown are part of the security engineering lifecycle. Infrastructure should be retained while evidence and publication work remains incomplete, and any future deletion must be planned and explicitly approved.