# Project 02 - AWS VPC Infrastructure as Code

## Overview

This project implements a segmented AWS network architecture using Terraform. It demonstrates how to build a multi-Availability Zone VPC with public, private application, and isolated database subnets, controlled routing, layered network security, private compute, and a private PostgreSQL database.

The architecture uses an internet-facing Application Load Balancer (ALB) to receive HTTP traffic and forward application requests to private EC2 instances. The database is deployed in isolated subnets and accepts PostgreSQL connections only from the application security group.

**Implementation status:** Infrastructure deployment, core functional validation, documentation, and sanitized CLI evidence are complete. Screenshot collection, final security scanning, and repository publication remain.

## Objectives

- Build a dedicated VPC using reusable Terraform modules.
- Separate public, private application, and isolated database network tiers.
- Deploy the network across two Availability Zones.
- Configure an Internet Gateway and one NAT Gateway per Availability Zone.
- Apply least-privilege security groups and custom network ACLs.
- Deploy private EC2 application instances without public IPv4 addresses.
- Provide administrative access through AWS Systems Manager Session Manager without SSH or a bastion host.
- Deploy an encrypted, private Amazon RDS for PostgreSQL database.
- Configure VPC Flow Logs for CloudWatch Logs and Amazon S3.
- Configure an S3 Gateway VPC endpoint for private S3 access.
- Expose the application through an internet-facing Application Load Balancer.
- Validate application health, database connectivity, and TLS encryption.
- Manage infrastructure through Terraform modules and environment-specific configuration.

## Architecture

See [architecture.mmd](./docs/architecture.mmd).

### Network design

| Component | Configuration |
|---|---|
| AWS Region | ap-southeast-1 |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | ap-southeast-1a, ap-southeast-1b |
| Public subnet A | 10.0.1.0/24 |
| Public subnet B | 10.0.2.0/24 |
| Private application subnet A | 10.0.10.0/24 |
| Private application subnet B | 10.0.20.0/24 |
| Isolated database subnet A | 10.0.100.0/24 |
| Isolated database subnet B | 10.0.200.0/24 |

### Routing

- Public subnets use the Internet Gateway for internet routing.
- Application subnet A uses NAT Gateway A.
- Application subnet B uses NAT Gateway B.
- Database subnets have no default internet route.
- An S3 Gateway endpoint is associated with both application route tables and both database route tables.
- The main VPC route table remains local-only.

The two NAT Gateways provide Availability Zone-aligned outbound internet paths for private application instances. NAT Gateways incur ongoing hourly and data processing charges.

## AWS services and components

| Service | Purpose |
|---|---|
| Amazon VPC | Network isolation and CIDR management |
| Public and private subnets | Network segmentation across two AZs |
| Internet Gateway | Public subnet internet connectivity |
| NAT Gateways | Outbound internet access for private application subnets |
| Route tables | Explicit traffic routing |
| Security groups | Stateful workload-level traffic restrictions |
| Network ACLs | Stateless subnet-level traffic controls |
| Amazon EC2 | Private application compute |
| AWS Systems Manager | Private instance administration without SSH |
| Application Load Balancer | Public HTTP entry point and application traffic forwarding |
| Amazon RDS for PostgreSQL | Private relational database |
| AWS Secrets Manager | RDS-managed master credential storage and rotation |
| Amazon S3 Gateway endpoint | Private route to S3 services |
| VPC Flow Logs | Network traffic visibility |
| Amazon CloudWatch Logs | Flow Log storage and inspection |
| Amazon S3 | Flow Log archival storage |
| Terraform | Infrastructure as Code |

## Security design

### 1. Network segmentation

The VPC is separated into three subnet tiers:

- **Public:** Application Load Balancer and NAT Gateways.
- **Private application:** EC2 instances with no public IPv4 addresses.
- **Isolated data:** RDS database subnets without a default internet route.

The application and database tiers use separate route tables and security groups.

### 2. Security groups

| Security group | Inbound | Outbound |
|---|---|---|
| ALB | TCP 80 from 0.0.0.0/0 | TCP 8080 to application SG |
| Application | TCP 8080 from ALB SG | TCP 5432 to database SG; TCP 443 to 0.0.0.0/0 |
| Database | TCP 5432 from application SG | No outbound rules |

No inbound SSH access is configured. The database does not permit direct public access.

### 3. Network ACLs

Custom stateless network ACLs are associated with the public, application, and database subnet tiers.

The rules permit the required application, database, HTTPS, NAT return, and ephemeral-port traffic. Stateless return traffic is explicitly considered in the rule design.

The CLI inventory also reports the AWS-created default security group and default network ACL. These are distinct from the custom application security groups and tier-specific network ACLs described above. The default network ACL has no subnet associations in this deployment; the custom public, application, and database ACLs provide the intended subnet-level controls.

### 4. Private compute and administration

Two Amazon Linux 2023 EC2 instances run the application on TCP 8080. Both instances:

- Have no public IPv4 address.
- Use encrypted gp3 root volumes.
- Require IMDSv2.
- Use an EC2 instance profile with AmazonSSMManagedInstanceCore.
- Are managed through Systems Manager Session Manager.
- Do not require SSH or a bastion host.

### 5. Database protection

The RDS PostgreSQL deployment uses:

- Private isolated database subnets.
- Encryption at rest.
- A dedicated database security group.
- TCP 5432 access only from the application security group.
- RDS-managed master credentials in Secrets Manager.
- Seven-day backup retention.
- Deletion protection.
- Single-AZ deployment for this lab.

Database connections from both application instances were validated using PostgreSQL TLS with hostname verification.

### 6. Network monitoring

VPC Flow Logs capture ALL traffic and deliver records to:

- CloudWatch Logs with 14-day retention.
- Amazon S3 with a 90-day lifecycle policy.

The S3 bucket has public access blocked, server-side encryption, and a TLS-only bucket policy.

### 7. S3 private connectivity

An S3 Gateway endpoint is associated with the two application route tables and two database route tables. No interface VPC endpoints were deployed in this lab.

## Validation results

| Validation | Expected result | Observed result |
|---|---|---|
| Terraform formatting | No formatting changes required | PASS |
| Terraform validation | Configuration valid | PASS |
| VPC and subnet deployment | Dedicated VPC and six subnets | PASS |
| Route table configuration | Correct IGW, NAT, local, and S3 routes | PASS |
| Security group rules | Least-privilege workload traffic | PASS |
| Network ACL associations and rules | Correct subnet associations and required traffic | PASS |
| VPC Flow Logs | Both destinations receive traffic records | PASS |
| S3 Gateway endpoint | Available and associated with four private route tables | PASS |
| EC2 instance public addressing | No public IPv4 addresses | PASS |
| Systems Manager | Both EC2 instances managed and online | PASS |
| Application target health | Both targets healthy | PASS |
| ALB health endpoint | HTTP 200 and healthy response | PASS |
| ALB root endpoint | HTTP 200 | PASS |
| Repeated health requests | Six HTTP 200 responses | PASS |
| RDS availability and encryption | Available and encrypted | PASS |
| Database network connectivity | TCP 5432 reachable from both application instances | PASS |
| Database TLS | TLS 1.3 and certificate/hostname verification successful | PASS |
| Authenticated PostgreSQL test | SSM execution completed successfully on both instances | PASS |

The repeated ALB requests demonstrate successful responses. They do not independently prove which backend handled each request.

## Important lab limitations

- The ALB currently uses HTTP on port 80. HTTPS and ACM certificates were not configured.
- The application is a validation endpoint, not a production application.
- The RDS database is Single-AZ.
- NAT Gateways provide outbound connectivity and incur ongoing charges.
- Systems Manager and CloudWatch access currently use NAT-based connectivity rather than dedicated interface VPC endpoints.
- CloudWatch and S3 Flow Logs are both enabled, resulting in duplicate traffic-log storage and associated charges.
- The architecture is a learning and portfolio environment, not a production deployment.

## Cost considerations

Potential ongoing charges include:

- Two NAT Gateways and their data processing.
- Public IPv4 addresses associated with internet-facing resources.
- Application Load Balancer hourly and LCU usage.
- Two EC2 instances and encrypted EBS volumes.
- RDS instance, storage, backups, and database snapshots.
- CloudWatch Logs ingestion and storage.
- S3 Flow Log storage and requests.
- Data transfer.

The S3 Gateway endpoint has no hourly endpoint charge or data processing charge.

Review AWS Billing and Cost Explorer before extending the deployment or adding interface endpoints.

## Repository structure

```text
02-VPC-Infrastructure-as-Code/
|-- README.md
|-- docs/
|   |-- architecture.mmd
|   |-- implementation.md
|   |-- threat-model.md
|   |-- validation.md
|   |-- cost-and-teardown.md
|-- terraform/
|   |-- modules/
|   |   |-- vpc/
|   |   |-- security/
|   |   |-- compute/
|   |   |-- database/
|   |   |-- flow-logs/
|   |   |-- endpoints/
|   |   |-- load-balancer/
|   |-- environments/
|       |-- dev/
|-- scripts/
|-- evidence/
    |-- cli/
    |-- screenshots/
```

## Deployment and state handling

Terraform configuration is maintained under `terraform/`.

The local environment-specific `terraform.tfvars`, Terraform state, saved plans, and SSM request payloads are excluded from Git.

The Terraform dependency lockfile is retained for provider version reproducibility.

Terraform state contains sensitive infrastructure metadata and must be protected. Do not publish state files or saved plans.

## Teardown considerations

Do not destroy this environment until documentation, evidence collection, and GitHub publication have been completed and verified.

The RDS instance has deletion protection enabled. Any future teardown requires an explicit review of deletion protection, final snapshot requirements, snapshot retention costs, and dependent resources.

Do not remove shared or pre-existing VPC resources. The project uses a dedicated VPC and must not affect unrelated EKS or default VPC infrastructure.

## Evidence handling

Before publication:

- Redact AWS account identifiers where appropriate.
- Never publish AWS credentials, session tokens, passwords, or private keys.
- Never publish the RDS Secrets Manager SecretString.
- Do not publish Terraform state or saved plan files.
- Review SSM request payloads and CLI output for sensitive information.
- Review screenshots for account identifiers, secret values, and personal information.
