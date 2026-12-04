# Screenshot Evidence Guide

## 1. Purpose

This directory contains screenshots demonstrating the deployed AWS VPC Infrastructure as Code architecture and its security controls.

Screenshots complement the sanitized CLI evidence and provide visual confirmation of important AWS resource configurations.

## 2. Screenshot checklist

| Filename | Screenshot content |
|---|---|
| `01-vpc-overview.png` | Dedicated VPC details and CIDR |
| `02-subnet-layout.png` | Six subnets across two Availability Zones |
| `03-route-tables.png` | Public, application, and database routing |
| `04-nat-gateways.png` | Both NAT Gateways and their available state |
| `05-security-groups.png` | ALB, application, and database security group rules |
| `06-network-acls.png` | Custom NACL rules and subnet associations |
| `07-flow-logs.png` | CloudWatch and S3 Flow Logs configuration |
| `08-s3-gateway-endpoint.png` | Gateway endpoint state and route table associations |
| `09-private-ec2.png` | Two EC2 instances and private subnet placement |
| `10-systems-manager.png` | Both managed instances online |
| `11-rds-database.png` | RDS configuration, encryption, and public accessibility disabled |
| `12-load-balancer.png` | ALB state, scheme, and listener |
| `13-target-health.png` | Both application targets healthy |
| `14-application-health.png` | Browser or terminal output showing HTTP 200 health response |
| `15-database-tls-validation.png` | Sanitized TLS verification output |

## 3. Screenshot guidelines

- Capture genuine AWS Console or terminal output.
- Ensure resource state and relevant configuration values are visible.
- Use readable resolution and avoid unnecessary cropping.
- Keep screenshots focused on one validation objective.
- Use consistent filenames.
- Do not modify screenshots in ways that change the meaning of the evidence.

## 4. Sensitive information handling

Before saving screenshots:

- Hide AWS account identifiers when unnecessary.
- Never show access keys, secret keys, session tokens, or passwords.
- Never expose Secrets Manager SecretString values.
- Do not show private keys or credential files.
- Avoid displaying unrelated AWS resources.
- Review terminal output for sensitive environment variables and command arguments.
- Do not capture Terraform state or saved plan contents.

## 5. Recommended capture order

1. VPC and subnet layout.
2. Route tables and NAT Gateways.
3. Security groups and network ACLs.
4. Flow Logs and S3 Gateway endpoint.
5. Private EC2 instances and Systems Manager.
6. RDS configuration.
7. ALB and target health.
8. Application and database validation.

## 6. Final evidence review

Before publication:

- Confirm every screenshot matches the deployed project.
- Confirm the filename corresponds to its actual content.
- Confirm no credentials or secret values are visible.
- Confirm screenshots do not expose unrelated infrastructure.
- Ensure screenshots support the claims in the README and validation documentation.

Screenshots are supporting evidence and do not replace reproducible CLI validation.