# Threat Model and Security Risk Analysis

## 1. Purpose

This document identifies the primary threats affecting the AWS VPC Infrastructure as Code environment and describes the security controls implemented to reduce risk.

The assessment follows a defense-in-depth approach across network boundaries, compute, database, identity, and monitoring layers.

## 2. System scope

The assessment covers:

- Dedicated AWS VPC and subnet architecture.
- Internet Gateway and NAT Gateways.
- Public Application Load Balancer.
- Private EC2 application instances.
- Amazon RDS for PostgreSQL.
- Security groups and network ACLs.
- AWS Systems Manager administration.
- AWS Secrets Manager database credentials.
- VPC Flow Logs.
- S3 Gateway endpoint.
- Terraform infrastructure configuration.

## 3. Threat assessment

| ID | Threat | Potential impact | Implemented mitigation | Residual risk |
|---|---|---|---|---|
| T01 | Unauthorized public access to application instances | Server compromise | Private subnets, no public IPv4, no SSH ingress | Application vulnerabilities remain possible |
| T02 | Unauthorized database access | Data disclosure or modification | Isolated database subnets and database SG restricted to application SG | Compromised application could access permitted database operations |
| T03 | Unauthorized administrative access | Infrastructure compromise | Systems Manager and IAM instance profile; no bastion or SSH | IAM credential compromise remains possible |
| T04 | Excessive network permissions | Lateral movement | Least-privilege security groups and custom NACLs | Incorrect future rule changes could weaken isolation |
| T05 | Public database exposure | Data compromise | RDS public accessibility disabled; private subnet group | Misconfiguration during future changes remains possible |
| T06 | Credential disclosure | Unauthorized database access | RDS-managed credentials in Secrets Manager and rotation | Overly broad IAM permissions or application compromise |
| T07 | Unmonitored network activity | Delayed detection | VPC Flow Logs to CloudWatch Logs and S3 | Log review and alerting require operational processes |
| T08 | Insecure internet-facing entry point | Unauthorized application access | ALB security group and target group separation | HTTP-only listener does not provide transport encryption |
| T09 | Infrastructure configuration drift | Security control degradation | Terraform-managed infrastructure | Manual changes can cause drift |
| T10 | Accidental infrastructure deletion | Service disruption or data loss | RDS deletion protection and backup retention | Other resources still require careful lifecycle management |
| T11 | Compromise of application instance | Unauthorized internal access | Private subnet placement, IMDSv2, restricted SG rules | Application and operating-system vulnerabilities remain |
| T12 | Unencrypted database traffic | Credential or data interception | PostgreSQL TLS with certificate and hostname verification | Client configuration must continue enforcing TLS |

## 4. Security controls

### Network isolation

- Public, application, and database subnets are separated.
- Application EC2 instances have no public IPv4 addresses.
- RDS is deployed in isolated database subnets.
- Database route tables have no default internet route.

### Access control

- Security groups restrict traffic between workload tiers.
- Database ingress is permitted only from the application security group.
- SSH access is not enabled.
- Systems Manager is used for instance administration.

### Data protection

- EC2 root volumes use encryption.
- RDS storage is encrypted.
- RDS-managed master credentials are stored in Secrets Manager.
- PostgreSQL TLS connections are verified using the RDS CA bundle and hostname verification.

### Monitoring

- VPC Flow Logs capture all network traffic.
- CloudWatch Logs retains Flow Logs for 14 days.
- S3 stores Flow Logs with a 90-day lifecycle policy.
- S3 public access is blocked and bucket access requires TLS.

### Infrastructure security

- Terraform modules provide reusable and consistent infrastructure definitions.
- Terraform state and saved plans are excluded from Git.
- Sensitive local configuration and SSM request payloads are excluded from publication.

## 5. Residual risks and future improvements

The following items remain outside the current lab implementation:

1. **HTTPS:** Configure an ACM certificate and an HTTPS listener on the ALB.
2. **Web Application Firewall:** Add AWS WAF managed rules and rate-based protection.
3. **Threat detection:** Integrate services such as GuardDuty and Security Hub.
4. **Centralized alerting:** Add actionable CloudWatch alarms and incident notification workflows.
5. **Private AWS service access:** Evaluate SSM and CloudWatch interface VPC endpoints to reduce NAT dependency.
6. **High availability:** Evaluate Multi-AZ RDS and additional application resilience controls.
7. **Application hardening:** Add application authentication, secure headers, patch management, and vulnerability scanning.
8. **Terraform security:** Add automated static analysis and policy checks to the deployment pipeline.

## 6. Risk prioritization

| Priority | Risk | Recommended action |
|---|---|---|
| High | HTTP-only application listener | Add HTTPS and redirect HTTP to HTTPS |
| High | Compromised application credentials | Maintain least-privilege IAM and rotate credentials |
| Medium | Application vulnerabilities | Add code scanning and runtime patching |
| Medium | Insufficient operational alerting | Establish monitoring and incident response |
| Medium | Manual infrastructure drift | Add scheduled Terraform drift reviews |
| Low | NAT and endpoint cost exposure | Monitor usage and review endpoint architecture |

Priority describes the recommended follow-up attention for this lab, not a formal quantitative risk score.

## 7. Conclusion

The architecture applies network segmentation, least-privilege security groups, stateless subnet controls, private compute, private database access, encrypted storage, managed administration, and network traffic logging.

The implementation reduces direct exposure of application and database resources while providing a foundation for further cloud security engineering improvements.