# Implementation Guide

## 1. Overview

This document describes the implementation of the AWS VPC Infrastructure as Code project.

Infrastructure is provisioned using Terraform with reusable modules and a dedicated development environment in AWS Singapore (`ap-southeast-1`).

The deployment includes a segmented VPC, public and private routing, network security controls, private EC2 instances, an Application Load Balancer, Amazon RDS for PostgreSQL, VPC Flow Logs, and an S3 Gateway endpoint.

## 2. Terraform structure

The infrastructure is organized into reusable modules:

| Module | Responsibility |
|---|---|
| vpc | VPC, subnets, Internet Gateway, NAT Gateways, and route tables |
| security | Security groups and network ACLs |
| compute | Private EC2 instances, IAM instance profile, and bootstrap configuration |
| database | RDS PostgreSQL instance, subnet group, and database configuration |
| flow-logs | CloudWatch and S3 VPC Flow Logs |
| endpoints | S3 Gateway VPC endpoint |
| load-balancer | Application Load Balancer, target group, and listener |

The development environment composes these modules through its root Terraform configuration.

## 3. Network implementation

### VPC

- CIDR: `10.0.0.0/16`
- Region: `ap-southeast-1`
- Availability Zones: `ap-southeast-1a` and `ap-southeast-1b`

### Subnets

| Subnet | CIDR | Tier |
|---|---|---|
| public-a | 10.0.1.0/24 | Public |
| public-b | 10.0.2.0/24 | Public |
| app-a | 10.0.10.0/24 | Private application |
| app-b | 10.0.20.0/24 | Private application |
| data-a | 10.0.100.0/24 | Isolated database |
| data-b | 10.0.200.0/24 | Isolated database |

### Routing

Public subnet route tables provide internet connectivity through the Internet Gateway.

Each private application subnet uses its AZ-aligned NAT Gateway for outbound internet connectivity.

Database subnet route tables do not have a default internet route.

An S3 Gateway endpoint is associated with the two application and two database route tables.

## 4. Network security implementation

### Security groups

Security groups enforce application-tier and database-tier traffic restrictions.

- ALB accepts HTTP on TCP 80.
- ALB forwards application traffic to TCP 8080.
- Application instances accept TCP 8080 only from the ALB security group.
- Application instances can connect to PostgreSQL on TCP 5432 through the database security group.
- Database ingress is restricted to the application security group.
- Application outbound HTTPS is permitted for required AWS service access through NAT.

No SSH ingress rule is configured.

### Network ACLs

Custom network ACLs are associated with the public, application, and database subnet tiers.

Rules account for stateless request and return traffic, including ephemeral TCP ports.

Security groups provide stateful workload-level controls, while network ACLs provide stateless subnet-level controls.

## 5. Compute implementation

Two Amazon Linux 2023 EC2 instances are deployed in separate private application subnets.

| Setting | Configuration |
|---|---|
| Instance type | t3.micro |
| Operating system | Amazon Linux 2023 |
| Application port | TCP 8080 |
| Public IPv4 | Disabled |
| Root volume | 8 GiB encrypted gp3 |
| Metadata service | IMDSv2 required |
| Administration | AWS Systems Manager |

The application exposes a `/health` endpoint for target group health checks.

Systems Manager Session Manager provides administrative access without public SSH access or a bastion host.

## 6. Database implementation

Amazon RDS for PostgreSQL is deployed in the isolated database subnet group.

| Setting | Configuration |
|---|---|
| Engine | PostgreSQL 18.3 |
| Instance class | db.t3.micro |
| Storage | 20 GiB gp3 |
| Encryption | Enabled |
| Deployment | Single-AZ |
| Public accessibility | Disabled |
| Backup retention | 7 days |
| Deletion protection | Enabled |
| Database port | TCP 5432 |

RDS-managed master credentials are stored in AWS Secrets Manager, with automatic rotation enabled.

Database access is restricted to the application security group.

## 7. Application Load Balancer

An internet-facing Application Load Balancer is deployed in both public subnets.

The target group forwards requests to both private EC2 instances on TCP 8080.

The health check path is `/health`.

The current lab listener uses HTTP on port 80. HTTPS and ACM certificates are outside the current implementation scope.

## 8. VPC Flow Logs

VPC Flow Logs capture all traffic.

Two destinations are configured:

- CloudWatch Logs with 14-day retention.
- Amazon S3 with a 90-day lifecycle policy.

The S3 bucket uses server-side encryption, public access blocking, and a TLS-only bucket policy.

## 9. S3 Gateway endpoint

An S3 Gateway endpoint provides private S3 routing through the associated private route tables.

It is associated with:

- Application route table A.
- Application route table B.
- Database route table A.
- Database route table B.

The endpoint does not require an hourly endpoint charge.

## 10. Deployment workflow

The Terraform workflow follows these stages:

1. Initialize Terraform.
2. Format Terraform configuration.
3. Validate configuration.
4. Review the execution plan.
5. Review proposed infrastructure changes.
6. Obtain approval before applying.
7. Apply the approved plan.
8. Validate deployed AWS resources.
9. Capture sanitized CLI evidence.

Example validation commands:

```powershell
terraform fmt -recursive
terraform init
terraform validate
terraform plan
```

Review all planned changes before applying infrastructure modifications.

## 11. Operational considerations

- NAT Gateways and the ALB incur ongoing charges.
- EC2 and RDS incur compute and storage charges.
- CloudWatch ingestion and retention incur charges.
- S3 Flow Log storage and requests incur charges.
- Database deletion protection must be reviewed before any teardown.
- Terraform state and saved plans must not be committed to Git.
- Credentials, secrets, and SSM request payloads must not be published.

## 12. Implementation outcome

The VPC, network security controls, private compute, RDS database, Flow Logs, S3 Gateway endpoint, and ALB have been deployed.

Core network, application, database, and TLS validation has been completed.

Documentation and evidence collection remain part of the repository publication process.