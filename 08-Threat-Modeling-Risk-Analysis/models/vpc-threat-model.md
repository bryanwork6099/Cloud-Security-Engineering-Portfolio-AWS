# Project 02 - VPC Infrastructure as Code Threat Model

## 1. Assessment Overview

**System:** Project 02 - VPC Infrastructure as Code
**Assessment Type:** Architecture-specific STRIDE threat model
**Primary Security Objectives:** Network isolation, controlled connectivity, infrastructure integrity, data confidentiality, and availability.

This assessment evaluates the documented multi-AZ AWS network architecture deployed using Terraform. It considers the network boundaries, compute tier, database tier, administrative access, network monitoring, and infrastructure lifecycle.

The model distinguishes existing documented controls from recommended improvements. It does not assume that proposed controls have been deployed or independently tested.

## 2. Architecture and Components

The documented architecture contains:

- A dedicated VPC using CIDR `10.0.0.0/16` in `ap-southeast-1`.
- Two Availability Zones: `ap-southeast-1a` and `ap-southeast-1b`.
- Two public subnets hosting the internet-facing Application Load Balancer.
- Two private application subnets hosting Amazon Linux 2023 EC2 instances.
- Two isolated database subnets hosting a private Amazon RDS for PostgreSQL instance.
- One NAT Gateway per Availability Zone.
- Security groups and custom network ACLs controlling network traffic.
- AWS Systems Manager Session Manager for administrative access.
- VPC Flow Logs delivered to CloudWatch Logs and Amazon S3.
- An Amazon S3 Gateway VPC endpoint associated with application and database route tables.
- Terraform-managed infrastructure configuration.

The application instances do not have public IPv4 addresses. The database is not publicly accessible and is placed in isolated database subnets.

### 2.1 Network Segmentation

| Tier | Subnet CIDR | Main components | Intended access |
|---|---|---|---|
| Public A | `10.0.1.0/24` | ALB | Internet-facing HTTP entry |
| Public B | `10.0.2.0/24` | ALB | Internet-facing HTTP entry |
| Private App A | `10.0.10.0/24` | EC2 application | ALB, database, outbound services |
| Private App B | `10.0.20.0/24` | EC2 application | ALB, database, outbound services |
| Isolated DB A | `10.0.100.0/24` | RDS subnet group | Application-tier database access |
| Isolated DB B | `10.0.200.0/24` | RDS subnet group | Application-tier database access |

### 2.2 Main Network Paths

| Source | Destination | Protocol / Port | Purpose |
|---|---|---|---|
| Internet | ALB | TCP 80 | Application entry |
| ALB security group | Application security group | TCP 8080 | Forward application requests |
| Application security group | Database security group | TCP 5432 | PostgreSQL connectivity |
| Application instances | External services | TCP 443 | Outbound HTTPS |
| Application instances | AWS Systems Manager | HTTPS | Managed administration |
| Application and database route tables | S3 Gateway endpoint | AWS-managed prefix list route | Private S3 access |

The architecture currently uses HTTP between clients and the ALB. HTTPS termination at the ALB is outside the documented implementation scope.

## 3. Trust Boundaries and Sensitive Assets

| Boundary | Description | Security significance |
|---|---|---|
| TB-VPC-01 | Internet-to-public-subnet boundary | Controls traffic entering the VPC through the ALB |
| TB-VPC-02 | Public-to-private application boundary | Restricts direct access to application instances |
| TB-VPC-03 | Application-to-database boundary | Limits database connectivity to the application tier |
| TB-VPC-04 | Administrative access boundary | Controls management access through Systems Manager |
| TB-VPC-05 | AWS service connectivity boundary | Controls access to AWS services and external destinations |
| TB-VPC-06 | Infrastructure management boundary | Protects Terraform configuration, state, and deployment permissions |
| TB-VPC-07 | Logging and evidence boundary | Protects network telemetry and investigation records |

Sensitive assets include:

- Application data processed by EC2 instances.
- RDS PostgreSQL records and database credentials.
- Secrets Manager database credentials.
- EC2 instance profiles and temporary IAM credentials.
- Terraform configuration and state files.
- Security group, route table, and network ACL configurations.
- VPC Flow Logs and related security telemetry.
- Administrative access sessions.

## 4. Data Flow and Security Controls

1. External clients send HTTP requests to the internet-facing ALB.
2. The ALB forwards application traffic to healthy EC2 targets over TCP 8080.
3. EC2 instances run in private subnets without public IPv4 addresses.
4. Application instances connect to the private RDS PostgreSQL database over TCP 5432.
5. Database connectivity is restricted through security-group references.
6. Administrative access uses Systems Manager Session Manager rather than direct SSH access.
7. Outbound application traffic uses the configured NAT Gateway paths.
8. S3 access from associated route tables uses the S3 Gateway endpoint.
9. VPC Flow Logs record network traffic for delivery to CloudWatch Logs and S3.
10. Terraform defines and manages the network and related infrastructure configuration.

## 5. Existing Security Controls and Evidence

| Control | Documented implementation | Evidence status |
|---|---|---|
| VPC segmentation | Separate public, private application, and isolated database subnets | Validated in Project 02 |
| Application isolation | EC2 instances have no public IPv4 addresses | Validated |
| Administrative access | Systems Manager Session Manager; no SSH/bastion access | Validated |
| Instance metadata protection | IMDSv2 required | Validated |
| Application ingress | App security group allows TCP 8080 from ALB security group | Validated |
| Database ingress | Database security group allows TCP 5432 from app security group | Validated |
| Database isolation | RDS private, not publicly accessible, in isolated subnet group | Validated |
| Database encryption | RDS storage encryption enabled | Validated |
| Database credentials | RDS-managed master credentials in Secrets Manager with automatic rotation | Documented and validated |
| Database transport encryption | PostgreSQL TLS 1.3 with hostname verification | Validated |
| Network monitoring | VPC Flow Logs capture all traffic to CloudWatch Logs | Validated |
| Log archive | VPC Flow Logs delivered to S3 with 90-day lifecycle configuration | Documented |
| Log retention | CloudWatch Logs retention set to 14 days | Validated |
| S3 access | S3 Gateway endpoint associated with application and database route tables | Validated |
| Infrastructure management | Terraform format and validation checks | Validated |
| Application entry | ALB HTTP listener on TCP 80 forwarding to application targets | Validated; HTTPS is not configured |

### 5.1 Known Architecture Limitations

- The ALB currently exposes HTTP on TCP 80; HTTPS termination and ACM certificate integration are not included.
- The application is a validation endpoint, not a production business application.
- RDS uses Single-AZ deployment, so database availability does not have Multi-AZ failover.
- NAT Gateways incur ongoing charges.
- Systems Manager and CloudWatch service connectivity uses NAT rather than dedicated interface VPC endpoints.
- Flow Logs are stored in both CloudWatch Logs and S3, creating duplicated storage and retention considerations.
- Terraform local state and saved plan files are excluded from version control, but ignore rules alone do not encrypt or otherwise protect local files.

## 6. STRIDE Threat Analysis

### VPC-01 - Unauthorized Access Through the Public Application Entry Point

**STRIDE:** Spoofing, Tampering, Information Disclosure

**Scenario:** An attacker sends malicious or unauthorized requests through the internet-facing ALB, attempting to exploit the application or obtain access to application resources.

**Potential impact:** Application compromise, unauthorized data access, or abuse of application functionality.

**Existing controls:** The ALB is the intended public entry point. Application instances are private and accept TCP 8080 traffic from the ALB security group rather than directly from the internet.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** Network segmentation limits direct access to application instances, but it does not prevent malicious HTTP requests from reaching the application through the ALB. The current HTTP-only listener also lacks transport encryption.

**Recommended mitigation:** Configure HTTPS using ACM, enforce secure application input handling, introduce appropriate application-layer protections such as AWS WAF, and monitor suspicious request patterns.

### VPC-02 - Unauthorized Direct Access to Application Instances

**STRIDE:** Spoofing, Elevation of Privilege

**Scenario:** An attacker attempts to connect directly to an EC2 application instance by targeting its private address or exploiting an overly permissive security group or network ACL.

**Potential impact:** Unauthorized access to application services, execution environment, or instance credentials.

**Existing controls:** EC2 instances have no public IPv4 addresses. Application security-group ingress on TCP 8080 is restricted to the ALB security group. Administrative access uses Session Manager.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 1 × Impact 5 = **5 Medium**.

**Rationale:** The private subnet placement and security-group source restriction substantially reduce direct exposure. Misconfiguration or compromise of an authorized source remains possible.

**Recommended mitigation:** Periodically review security-group rules and subnet routing, monitor configuration changes, and retain automated checks for unexpected public IP assignments or broad ingress rules.

### VPC-03 - Unauthorized Database Access

**STRIDE:** Spoofing, Information Disclosure, Elevation of Privilege

**Scenario:** An attacker attempts to access PostgreSQL directly from an unauthorized network location or compromised workload.

**Potential impact:** Exposure, modification, or destruction of database records.

**Existing controls:** RDS is private and not publicly accessible. Database security-group ingress is restricted to TCP 5432 from the application security group. Database storage is encrypted, and credentials are managed through Secrets Manager.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Network-level isolation limits direct database reachability, but a compromised application instance or stolen database credentials could still provide a path to the database.

**Recommended mitigation:** Apply least-privilege database roles, monitor database authentication and access, rotate credentials, and periodically verify database security-group and route-table configuration.

### VPC-04 - Compromise of an Application Instance

**STRIDE:** Spoofing, Tampering, Information Disclosure, Elevation of Privilege

**Scenario:** An attacker exploits an application vulnerability or compromises an authorized management session to gain code execution on an EC2 instance.

**Potential impact:** Application data exposure, unauthorized database access, theft or misuse of instance-role credentials, and lateral movement attempts.

**Existing controls:** Instances are private, IMDSv2 is required, instance storage is encrypted, and administration uses Session Manager.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Private networking and metadata protections reduce some attack paths, but they do not eliminate application vulnerabilities or the risk of a compromised workload.

**Recommended mitigation:** Maintain OS and application patching, harden the runtime, restrict instance-role permissions, monitor process and network activity, and consider workload detection controls.

### VPC-05 - Theft or Misuse of Administrative Access

**STRIDE:** Spoofing, Repudiation, Elevation of Privilege

**Scenario:** An attacker obtains credentials or compromises an IAM principal authorized to use Systems Manager Session Manager.

**Potential impact:** Unauthorized administrative access to private EC2 instances and potential access to application or database resources.

**Existing controls:** Direct SSH and public administrative access are not used. Session Manager provides the documented management path.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Session Manager removes the need for inbound SSH exposure, but access still depends on IAM authorization and protection of the initiating identity.

**Recommended mitigation:** Restrict Session Manager permissions, enforce MFA for administrative identities where supported, monitor session activity, and review administrative access regularly.

### VPC-06 - Security Group or Network ACL Misconfiguration

**STRIDE:** Tampering, Elevation of Privilege, Information Disclosure

**Scenario:** An infrastructure change introduces overly broad ingress or egress rules, weakens subnet boundaries, or allows unexpected communication between network tiers.

**Potential impact:** Unauthorized access to application instances or database resources and increased lateral movement opportunities.

**Existing controls:** Separate security groups are used for ALB, application, and database tiers. Custom network ACLs are associated with the relevant subnets. Terraform manages the infrastructure configuration.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Segmented security groups and Terraform-managed configuration reduce exposure, but incorrect code changes or unreviewed modifications can weaken the intended controls.

**Recommended mitigation:** Add automated policy checks for broad ingress and egress, require reviewed Terraform plans, alert on security-group and network ACL changes, and periodically compare deployed configuration with the approved baseline.

### VPC-07 - Exposure of Database Credentials

**STRIDE:** Information Disclosure, Spoofing

**Scenario:** Database credentials are exposed through application logs, local files, environment configuration, compromised workloads, or unauthorized access to Secrets Manager.

**Potential impact:** Unauthorized database authentication and possible exposure or modification of stored records.

**Existing controls:** RDS-managed master credentials are stored in Secrets Manager with automatic rotation. Database connectivity is restricted to the application security group. PostgreSQL TLS 1.3 with hostname verification is validated.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Centralized credential management and network restrictions reduce exposure, but credentials may still be accessed by an authorized or compromised workload.

**Recommended mitigation:** Restrict Secrets Manager access to the minimum required IAM principals, avoid logging credentials, monitor secret retrieval, and use dedicated least-privilege database identities for application access.

### VPC-08 - Inadequate Network Activity Detection

**STRIDE:** Repudiation, Information Disclosure

**Scenario:** Suspicious network communication occurs but is not detected or investigated because Flow Logs are incomplete, unavailable, or not reviewed.

**Potential impact:** Delayed detection of compromise, data exfiltration, or unauthorized network activity.

**Existing controls:** VPC Flow Logs capture all traffic and deliver records to CloudWatch Logs with 14-day retention and S3 with a 90-day lifecycle configuration.

**Inherent risk:** Likelihood 3 × Impact 4 = **12 High**.

**Residual risk:** Likelihood 2 × Impact 4 = **8 Medium**.

**Rationale:** Traffic logging provides useful telemetry, but logging alone does not establish active alerting, investigation, or response.

**Recommended mitigation:** Create detection rules for unusual network patterns, monitor Flow Log delivery and service health, protect log destinations from unauthorized modification, and document investigation procedures.

### VPC-09 - Terraform State or Saved Plan Exposure

**STRIDE:** Information Disclosure, Tampering, Elevation of Privilege

**Scenario:** Terraform state, saved plans, or local configuration files containing sensitive values are exposed through an insecure workstation, accidental repository commit, or unauthorized file access.

**Potential impact:** Disclosure of infrastructure details or sensitive values, and possible misuse of information to modify deployed infrastructure.

**Existing controls:** Terraform state, backup, variables, and saved plan files are excluded from version control by the documented ignore rules.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Excluding sensitive artifacts from Git reduces accidental repository exposure. Ignore rules do not encrypt local files, enforce filesystem access, or protect state stored elsewhere.

**Recommended mitigation:** Use an encrypted and access-controlled remote Terraform backend where appropriate, enable state locking, restrict local file access, protect saved plans, and scan repositories for accidentally committed sensitive artifacts.

### VPC-10 - Unauthorized Infrastructure Modification

**STRIDE:** Tampering, Elevation of Privilege, Denial of Service

**Scenario:** An unauthorized or compromised principal modifies Terraform configuration or AWS infrastructure settings, including routes, security groups, network ACLs, or database configuration.

**Potential impact:** Security control bypass, service disruption, or exposure of application and database resources.

**Existing controls:** Infrastructure is defined using Terraform, and Terraform formatting and validation checks have been performed.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Infrastructure as Code supports consistency and review, but the supplied evidence does not establish complete prevention of unauthorized changes or continuous drift detection.

**Recommended mitigation:** Restrict infrastructure modification permissions, require peer review and plan approval, protect the deployment pipeline, and monitor configuration drift.

### VPC-11 - Database Availability Disruption

**STRIDE:** Denial of Service, Tampering

**Scenario:** Database service becomes unavailable because of infrastructure failure, resource exhaustion, accidental modification, or malicious activity.

**Potential impact:** Application service interruption and loss of database availability.

**Existing controls:** RDS automated backups have seven-day retention, and deletion protection is enabled. The database is deployed Single-AZ.

**Inherent risk:** Likelihood 3 × Impact 4 = **12 High**.

**Residual risk:** Likelihood 3 × Impact 4 = **12 High**.

**Rationale:** Backups and deletion protection reduce some recovery and accidental deletion risks, but Single-AZ deployment does not provide automatic Multi-AZ failover.

**Recommended mitigation:** Evaluate Multi-AZ deployment against availability requirements, test database recovery procedures, monitor database health and resource utilization, and document recovery objectives.

### VPC-12 - Unencrypted Client-to-ALB Traffic

**STRIDE:** Information Disclosure, Tampering

**Scenario:** Client requests and responses travel over HTTP without transport encryption, allowing an attacker positioned on the network path to observe or modify traffic.

**Potential impact:** Exposure of sensitive information, session interception, or modification of application requests and responses.

**Existing controls:** The ALB forwards requests to private application instances. PostgreSQL traffic uses TLS 1.3 with hostname verification. However, the public ALB listener is HTTP on TCP 80.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Rationale:** Private backend networking and encrypted database transport do not protect the client-to-ALB connection. HTTPS is not currently configured, so the principal risk remains unmitigated.

**Recommended mitigation:** Configure an HTTPS listener using an ACM certificate, redirect HTTP requests to HTTPS, and ensure secure session and cookie handling in the application.

## 7. Important Exclusions and Limitations

- This assessment does not claim that the validation application is production-ready.
- The public ALB listener is HTTP-only; HTTPS is a recommended improvement, not an existing control.
- RDS is Single-AZ; Multi-AZ availability is not established.
- Flow Logs are configured, but active threat detection and incident response are not inferred from logging alone.
- NAT Gateways and service endpoints are considered as documented network paths; no claim is made that all outbound traffic is restricted to approved destinations.
- Terraform ignore rules are not treated as encryption or complete protection of local state.
- Recommendations in this document must not be interpreted as deployed controls unless separately validated.

## 8. Assessment Conclusion

The documented VPC architecture provides meaningful network segmentation through public, private application, and isolated database tiers. Private EC2 instances, security-group references, Session Manager administration, IMDSv2 enforcement, encrypted RDS storage, database TLS, and VPC Flow Logs contribute to its security posture.

The most significant residual concerns are unencrypted client-to-ALB traffic, application and credential compromise, infrastructure configuration changes, and Single-AZ database availability. These risks should be prioritized in the consolidated Project 08 risk register.

The assessment should be revisited when the network topology, security-group rules, administrative access model, database deployment, or infrastructure automation changes.