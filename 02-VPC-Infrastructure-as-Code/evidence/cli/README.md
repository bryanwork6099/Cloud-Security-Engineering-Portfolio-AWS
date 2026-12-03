# CLI Evidence Guide

## 1. Purpose

This directory contains sanitized AWS CLI and Terraform validation evidence for the AWS VPC Infrastructure as Code project.

Evidence demonstrates that the deployed architecture, security controls, private compute, database, monitoring, and application entry point were validated.

## 2. Evidence collection principles

All evidence must be reviewed before publication.

Never commit:

- AWS access keys or secret keys.
- Session tokens.
- Passwords or database credentials.
- Secrets Manager SecretString values.
- Private keys or certificates containing private key material.
- Terraform state files.
- Terraform saved plans.
- Raw SSM request payloads.
- Unredacted account identifiers where unnecessary.
- Environment-specific sensitive configuration.

Only sanitized command output and relevant verification results should be published.

## 3. Recommended evidence files

| Evidence file | What it demonstrates |
|---|---|
| `01-terraform-validation.txt` | Terraform initialization, formatting, and validation |
| `02-vpc-subnets.txt` | VPC CIDR and six subnet configuration |
| `03-route-tables.txt` | IGW, NAT, local, and S3 endpoint routes |
| `04-security-groups.txt` | Least-privilege SG rules |
| `05-network-acls.txt` | Custom NACL rules and associations |
| `06-flow-logs.txt` | Flow Log configuration and delivery status |
| `07-s3-endpoint.txt` | S3 Gateway endpoint state and associations |
| `08-ec2-instances.txt` | Private EC2 configuration and public IP absence |
| `09-ssm-managed-instances.txt` | Systems Manager managed instance status |
| `10-load-balancer.txt` | ALB state, listener, and target health |
| `11-rds-configuration.txt` | RDS engine, encryption, public access, and protection |
| `12-database-connectivity.txt` | Sanitized TCP and PostgreSQL TLS validation |
| `13-application-http-tests.txt` | HTTP health and root endpoint responses |
| `14-temporary-iam-policy-cleanup.txt` | Removal of the temporary Secrets Manager read permission |

## 4. Suggested AWS CLI commands

Run commands from PowerShell using the approved project AWS region.

### VPC and subnets

```powershell
aws ec2 describe-vpcs --region ap-southeast-1
aws ec2 describe-subnets --region ap-southeast-1
```

### Route tables

```powershell
aws ec2 describe-route-tables --region ap-southeast-1
```

### Security groups

```powershell
aws ec2 describe-security-groups --region ap-southeast-1
```

### Network ACLs

```powershell
aws ec2 describe-network-acls --region ap-southeast-1
```

### Flow Logs

```powershell
aws ec2 describe-flow-logs --region ap-southeast-1
```

### S3 Gateway endpoint

```powershell
aws ec2 describe-vpc-endpoints --region ap-southeast-1
```

### EC2 instances

```powershell
aws ec2 describe-instances --region ap-southeast-1
```

### Systems Manager

```powershell
aws ssm describe-instance-information --region ap-southeast-1
```

### Load Balancer

```powershell
aws elbv2 describe-load-balancers --region ap-southeast-1
aws elbv2 describe-listeners --region ap-southeast-1
aws elbv2 describe-target-health --region ap-southeast-1
```

### RDS

```powershell
aws rds describe-db-instances --region ap-southeast-1
```

Do not use commands that output secret values.

## 5. Evidence sanitization

Before publishing:

1. Replace AWS account IDs with `[REDACTED]` where appropriate.
2. Remove secret ARNs if they are not needed to demonstrate the result.
3. Remove passwords, session tokens, and access keys.
4. Review private hostnames and IP addresses for unnecessary exposure.
5. Remove unrelated infrastructure details.
6. Confirm no SSM payload or Terraform state content is included.

## 6. Evidence naming

Use numbered filenames so evidence can be reviewed in a predictable order.

Keep command output readable and include a short description of the validation being demonstrated.

## 7. Final review

Before committing evidence:

- Inspect every file.
- Confirm no secrets or credentials are present.
- Confirm output relates to the dedicated project VPC.
- Confirm no unrelated EKS or default VPC resources are represented as project resources.
- Confirm all evidence supports claims made in the project documentation.

Evidence should be accurate, reproducible, and limited to the deployed environment.