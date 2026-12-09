# Project 02 - VPC Data Flow and Trust Boundaries

## 1. Purpose

This document describes the data flows, network paths, and trust boundaries in Project 02 - VPC Infrastructure as Code.

It supports the Project 02 STRIDE threat model by showing how external requests reach private application instances, how applications communicate with the database, and how administrative access and network monitoring operate.

## 2. Architecture Summary

The architecture uses:

- One dedicated VPC with CIDR `10.0.0.0/16`.
- Two Availability Zones: `ap-southeast-1a` and `ap-southeast-1b`.
- Two public subnets for the internet-facing ALB.
- Two private application subnets for EC2 instances.
- Two isolated database subnets for RDS PostgreSQL.
- One NAT Gateway in each Availability Zone.
- Security groups and custom network ACLs.
- Systems Manager Session Manager for administration.
- VPC Flow Logs delivered to CloudWatch Logs and S3.
- An S3 Gateway VPC endpoint.

## 3. Network Segmentation

| Tier | Subnet | CIDR | Main resource |
|---|---|---|---|
| Public A | Public subnet A | `10.0.1.0/24` | ALB |
| Public B | Public subnet B | `10.0.2.0/24` | ALB |
| Application A | Private app subnet A | `10.0.10.0/24` | EC2 |
| Application B | Private app subnet B | `10.0.20.0/24` | EC2 |
| Database A | Isolated DB subnet A | `10.0.100.0/24` | RDS subnet group |
| Database B | Isolated DB subnet B | `10.0.200.0/24` | RDS subnet group |

The database subnets do not have a default internet route. The RDS instance is not publicly accessible.

## 4. Data Flow Diagram

```mermaid id="m4c9vb"
flowchart TB
    CLIENT["External Client"]
    INTERNET["Internet"]
    ALB["Internet-Facing ALB<br/>HTTP TCP 80"]
    APP_A["EC2 Application A<br/>Private Subnet A<br/>TCP 8080"]
    APP_B["EC2 Application B<br/>Private Subnet B<br/>TCP 8080"]
    RDS["RDS PostgreSQL<br/>Private Isolated Database<br/>TCP 5432"]
    SM["AWS Systems Manager"]
    ADMIN["Authorized Administrator"]
    NAT_A["NAT Gateway A"]
    NAT_B["NAT Gateway B"]
    S3["Amazon S3"]
    S3EP["S3 Gateway Endpoint"]
    FLOW["VPC Flow Logs"]
    CW["CloudWatch Logs"]
    ARCHIVE["S3 Flow Log Destination"]

    CLIENT --> INTERNET
    INTERNET --> ALB
    ALB -->|"TCP 8080"| APP_A
    ALB -->|"TCP 8080"| APP_B
    APP_A -->|"PostgreSQL TLS 1.3<br/>TCP 5432"| RDS
    APP_B -->|"PostgreSQL TLS 1.3<br/>TCP 5432"| RDS

    ADMIN --> SM
    SM -.-> APP_A
    SM -.-> APP_B

    APP_A --> NAT_A
    APP_B --> NAT_B

    APP_A -.-> S3EP
    APP_B -.-> S3EP
    S3EP --> S3

    FLOW --> CW
    FLOW --> ARCHIVE
```

**Diagram notes:**

- Client-to-ALB traffic uses HTTP on TCP 80 in the documented implementation.
- The ALB forwards application traffic over TCP 8080.
- Database communication uses PostgreSQL TLS 1.3 with hostname verification.
- Administrative access uses Systems Manager Session Manager.
- NAT Gateways provide configured outbound connectivity.
- S3 access from associated route tables uses the S3 Gateway endpoint.
- Flow Logs provide network telemetry; they do not themselves establish active threat detection.

## 5. Trust Boundary Analysis

| Boundary ID | Boundary | Protected resource | Main threat |
|---|---|---|---|
| TB-VPC-01 | Internet to public ALB | Public application entry point | Malicious or intercepted HTTP traffic |
| TB-VPC-02 | ALB to private application tier | EC2 application instances | Unauthorized direct access |
| TB-VPC-03 | Application to database tier | RDS PostgreSQL | Unauthorized database connections |
| TB-VPC-04 | Administrator to EC2 | Private compute instances | Compromised administrative identity |
| TB-VPC-05 | Application to external services | Outbound network paths | Uncontrolled outbound communication |
| TB-VPC-06 | Application/database to S3 | S3 Gateway endpoint and S3 resources | Unauthorized S3 access |
| TB-VPC-07 | Network telemetry to log destinations | CloudWatch Logs and S3 | Log loss, modification, or unauthorized access |
| TB-VPC-08 | Terraform operator to AWS infrastructure | Network and service configuration | Unauthorized infrastructure changes |

## 6. Security Group Relationships

| Security group | Direction | Source / Destination | Protocol | Port |
|---|---|---|---|---|
| ALB SG | Inbound | `0.0.0.0/0` | TCP | 80 |
| ALB SG | Outbound | Application SG | TCP | 8080 |
| Application SG | Inbound | ALB SG | TCP | 8080 |
| Application SG | Outbound | Database SG | TCP | 5432 |
| Application SG | Outbound | `0.0.0.0/0` | TCP | 443 |
| Database SG | Inbound | Application SG | TCP | 5432 |

Security groups are stateful. The table summarizes the documented security-group rules rather than every automatically permitted response flow.

Custom network ACLs are also associated with the relevant subnet tiers. They provide an additional subnet-level filtering layer.

## 7. Data Protection Controls

| Data or resource | Documented protection |
|---|---|
| EC2 root volumes | Encrypted gp3 storage |
| EC2 metadata | IMDSv2 required |
| RDS storage | Encryption enabled |
| RDS credentials | Secrets Manager-managed credentials and automatic rotation |
| Database connection | PostgreSQL TLS 1.3 with hostname verification |
| VPC traffic records | CloudWatch Logs, 14-day retention |
| Archived flow records | S3 lifecycle configuration, 90 days |
| S3 access | S3 Gateway endpoint, public access blocked, encryption and TLS-only bucket policy |

## 8. Threat Scenarios by Data Flow

| Flow ID | Data flow | Potential threat | Related threat ID |
|---|---|---|---|
| DF-VPC-01 | Client to ALB | Traffic interception or malicious HTTP requests | VPC-01, VPC-12 |
| DF-VPC-02 | ALB to EC2 | Unauthorized access to private application instances | VPC-02 |
| DF-VPC-03 | EC2 to RDS | Unauthorized database access or credential misuse | VPC-03, VPC-07 |
| DF-VPC-04 | Administrator to EC2 through SSM | Compromised administrative identity | VPC-05 |
| DF-VPC-05 | EC2 to external services through NAT | Malicious or excessive outbound communication | VPC-04 |
| DF-VPC-06 | Application to S3 through Gateway endpoint | Unauthorized S3 access | VPC-04 |
| DF-VPC-07 | VPC Flow Logs to destinations | Loss or unauthorized modification of telemetry | VPC-08 |
| DF-VPC-08 | Terraform changes to AWS infrastructure | Unauthorized network or resource configuration changes | VPC-06, VPC-10 |

## 9. Important Limitations

- The ALB currently accepts HTTP on TCP 80; HTTPS is not configured.
- RDS is Single-AZ.
- NAT Gateway connectivity is used for outbound service access where configured.
- Dedicated interface endpoints for Systems Manager and CloudWatch are not included.
- The S3 Gateway endpoint does not imply that every S3 bucket is accessible; IAM and bucket policies still govern access.
- Flow Logs are telemetry, not proof that suspicious activity is detected or investigated.
- The diagram is a logical representation and does not replace the deployed AWS configuration.

## 10. Conclusion

The VPC architecture uses multiple network trust boundaries to separate public entry, private application workloads, and isolated database resources.

The most important security considerations are protecting the public HTTP entry point, maintaining strict application-to-database access, securing administrative identities, and protecting infrastructure configuration and