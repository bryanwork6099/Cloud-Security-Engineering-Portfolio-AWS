# Attack Tree - Unauthorized Data Exfiltration

## 1. Purpose

This attack tree examines potential paths an attacker could use to obtain and exfiltrate sensitive information from Project 02 - VPC Infrastructure as Code.

It focuses on the private application tier, RDS PostgreSQL database, administrative access, credentials, and network boundaries.

The scenarios are analytical possibilities, not claims that these attacks occurred or that the architecture was subjected to penetration testing.

## 2. Attack Objective

**Root Goal:** Obtain sensitive application or database information and transfer it to an unauthorized destination.

## 3. Attack Tree Diagram

```mermaid
flowchart TD
    ROOT{"Exfiltrate sensitive data"}

    ROOT --> A["Compromise application workload"]
    ROOT --> B["Obtain database credentials"]
    ROOT --> C["Compromise administrative access"]
    ROOT --> D["Exploit network or access misconfiguration"]

    A --> A1["Exploit application vulnerability"]
    A --> A2["Abuse application dependencies"]
    A --> A3["Obtain instance-role credentials"]
    A1 --> A4["Access application data"]
    A2 --> A4
    A3 --> A5["Access permitted AWS resources"]

    B --> B1["Obtain Secrets Manager access"]
    B --> B2["Find credentials in logs or files"]
    B --> B3["Compromise authorized workload"]
    B1 --> B4["Authenticate to PostgreSQL"]
    B2 --> B4
    B3 --> B4

    C --> C1["Compromise administrator identity"]
    C --> C2["Abuse excessive SSM permissions"]
    C1 --> C3["Start unauthorized SSM session"]
    C2 --> C3
    C3 --> C4["Access workload data or credentials"]

    D --> D1["Exploit broad security-group rules"]
    D --> D2["Exploit unintended route paths"]
    D --> D3["Exploit weak storage permissions"]
    D1 --> D4["Reach protected resources"]
    D2 --> D4
    D3 --> D5["Access stored data"]

    A4 --> EXFIL["Transfer data to unauthorized destination"]
    A5 --> EXFIL
    B4 --> EXFIL
    C4 --> EXFIL
    D4 --> EXFIL
    D5 --> EXFIL
```

## 4. Attack Path Analysis

### Path A - Application Workload Compromise

**Entry condition:** An attacker exploits a vulnerability in the application, its dependencies, or its execution environment.

**Potential progression:**

1. Reach the application through its public ALB entry point.
2. Exploit an application weakness.
3. Obtain unauthorized execution or access within an application instance.
4. Attempt to access application data, database connectivity, or instance-role permissions.
5. Attempt to transfer accessible information outside the intended environment.

**Existing controls:**

- Application EC2 instances have no public IPv4 addresses.
- Application security-group ingress is restricted to the ALB security group.
- IMDSv2 is required.
- EC2 root volumes are encrypted.
- Database access is restricted to the application security group.

**Residual concern:** A compromised application instance may still access resources legitimately available to the workload.

### Path B - Database Credential Compromise

**Entry condition:** An attacker obtains database credentials or compromises a workload authorized to retrieve them.

**Potential progression:**

1. Obtain access to a compromised application instance or secret-management path.
2. Attempt to retrieve database credentials from Secrets Manager or another exposed location.
3. Authenticate to PostgreSQL.
4. Query data permitted by the database identity.
5. Attempt unauthorized data transfer.

**Existing controls:**

- RDS is private and not publicly accessible.
- Database security-group ingress is restricted to the application security group.
- Master credentials are managed through Secrets Manager with automatic rotation.
- PostgreSQL TLS 1.3 with hostname verification is validated.

**Residual concern:** A compromised authorized workload or overprivileged database identity may still access sensitive records.

### Path C - Administrative Access Compromise

**Entry condition:** An attacker compromises an IAM identity authorized to use Systems Manager.

**Potential progression:**

1. Obtain or misuse administrative credentials.
2. Attempt to start an unauthorized Session Manager session.
3. Access an application instance.
4. Attempt to inspect data, credentials, or application processes.
5. Attempt to transfer accessible information externally.

**Existing controls:**

- Administrative access uses Systems Manager Session Manager.
- EC2 instances have no public IPv4 addresses.
- Direct SSH and bastion access are not used.

**Residual concern:** Session Manager reduces network exposure but does not eliminate the risk of compromised administrative identities or excessive permissions.

### Path D - Network or Access-Control Misconfiguration

**Entry condition:** A security group, network ACL, route, IAM policy, or storage permission is weakened.

**Potential progression:**

1. Identify an unintended network or authorization path.
2. Reach a resource that should be restricted.
3. Attempt to obtain application, database, or stored data.
4. Transfer accessible information to an unauthorized destination.

**Existing controls:**

- Separate security groups protect ALB, application, and database tiers.
- Custom network ACLs are associated with relevant subnets.
- Terraform defines infrastructure configuration.
- S3 access uses a Gateway endpoint for associated route tables.

**Residual concern:** Configuration changes can weaken intended boundaries if they are not reviewed and validated.

## 5. Security Control Mapping

| Attack path | Existing control | Additional recommended protection |
|---|---|---|
| Application compromise | Private instances, restricted ingress, IMDSv2 | Application patching, runtime monitoring, least-privilege instance role |
| Database credential compromise | Secrets Manager, restricted database ingress, TLS | Least-privilege database identities, secret-access monitoring |
| Administrative compromise | Session Manager, no public SSH | MFA, restricted SSM permissions, session monitoring |
| Network misconfiguration | Segmented security groups, custom NACLs, Terraform | Automated policy checks, change monitoring, drift detection |
| Unauthorized outbound transfer | Configured network controls and Flow Logs | Egress monitoring, destination restrictions, data-access alerts |

## 6. Risk Assessment Considerations

The following scenarios should be prioritized in the consolidated risk register:

- Compromise of an application workload with database access.
- Exposure or misuse of database credentials.
- Compromise of administrative identities.
- Unauthorized changes to network and storage permissions.
- Unmonitored or excessive outbound data transfer.

The attack tree does not assign separate numerical risk scores. Risk scores are maintained centrally using the portfolio's Likelihood × Impact methodology.

## 7. Detection and Investigation Considerations

Relevant telemetry and evidence may include:

- VPC Flow Logs for unusual network communication.
- CloudWatch Logs for application and infrastructure activity.
- CloudTrail records for relevant AWS API operations.
- Secrets Manager access activity.
- Systems Manager session records.
- Database authentication and audit information, where configured.

The existence of Flow Logs or AWS audit services does not establish that alerts, retention, or active investigation procedures are configured.

## 8. Assumptions and Limitations

- The application is a validation endpoint, not a production business application.
- The model does not claim that data exfiltration has occurred.
- The model does not claim that penetration testing has been performed.
- No dedicated data-loss prevention control is established by the supplied Project 02 evidence.
- Existing controls are based on documented architecture and validation evidence.
- Additional protections are recommendations unless separately implemented and verified.

## 9. Conclusion

Data exfiltration risk in Project 02 is primarily associated with application compromise, database credential misuse, administrative identity compromise, and network or access-control misconfiguration.

The architecture's private subnets, security-group segmentation, Secrets Manager integration, Session Manager access, database TLS, and Flow Logs reduce several attack paths.

The remaining priority is to strengthen workload security, monitor sensitive data access, review outbound connectivity, and ensure that security telemetry is actively evaluated.