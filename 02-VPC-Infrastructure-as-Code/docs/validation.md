# Infrastructure Validation and Test Results

## 1. Purpose

This document records the validation performed on the AWS VPC Infrastructure as Code deployment.

The objective is to verify that the deployed infrastructure matches the intended architecture and that the primary network, application, database, and security controls function as expected.

## 2. Terraform validation

| Test | Expected result | Result |
|---|---|---|
| `terraform fmt -recursive` | Terraform files formatted | PASS |
| `terraform init` | Providers and modules initialized | PASS |
| `terraform validate` | Configuration valid | PASS |
| Terraform deployment | Approved resources created | PASS |
| Terraform state | Local state maintained and excluded from Git | PASS |

The AWS provider lockfile is retained to support reproducible provider selection.

## 3. VPC and subnet validation

Verified:

- Dedicated VPC deployed with CIDR `10.0.0.0/16`.
- Six subnets deployed across two Availability Zones.
- Public, private application, and isolated database tiers are separated.
- Existing EKS and default VPCs remain untouched.
- Internet Gateway attached to the dedicated VPC.
- Two NAT Gateways deployed, one in each Availability Zone.

| Subnet | CIDR | Expected configuration |
|---|---|---|
| public-a | 10.0.1.0/24 | Public routing |
| public-b | 10.0.2.0/24 | Public routing |
| app-a | 10.0.10.0/24 | Private routing through NAT A |
| app-b | 10.0.20.0/24 | Private routing through NAT B |
| data-a | 10.0.100.0/24 | Isolated database routing |
| data-b | 10.0.200.0/24 | Isolated database routing |

**Result: PASS**

## 4. Route table validation

Verified:

- Public default routes point to the Internet Gateway.
- Application subnet A uses NAT Gateway A.
- Application subnet B uses NAT Gateway B.
- Database route tables have no default internet route.
- S3 Gateway endpoint routes are present in the four private route tables.
- The main route table remains local-only.

**Result: PASS**

## 5. Security group validation

| Security group | Verified control |
|---|---|
| ALB SG | TCP 80 ingress; TCP 8080 egress to application SG |
| Application SG | TCP 8080 ingress from ALB SG |
| Application SG | TCP 5432 egress to database SG |
| Application SG | TCP 443 egress for required outbound access |
| Database SG | TCP 5432 ingress only from application SG |
| Database SG | No outbound rules |

No SSH ingress rule was configured.

**Result: PASS**

## 6. Network ACL validation

Verified custom network ACLs for public, application, and database subnet tiers.

Checks included:

- Correct subnet associations.
- Application traffic from the ALB subnet tier.
- PostgreSQL traffic from application CIDRs.
- Required ephemeral TCP return traffic.
- HTTPS and NAT-related traffic.
- Stateless return-path rules.

**Result: PASS**

## 7. VPC Flow Logs validation

Two VPC Flow Logs were deployed with traffic type `ALL`.

| Destination | Configuration | Validation |
|---|---|---|
| CloudWatch Logs | 14-day retention | ACCEPT and REJECT records observed |
| Amazon S3 | 90-day lifecycle | Compressed Flow Log objects delivered |

Additional S3 checks:

- Public access block enabled.
- Server-side encryption enabled.
- TLS-only bucket policy.
- Delivery permissions scoped to the expected AWS service context.

Flow Log status was verified as successful, with no delivery errors observed during validation.

**Result: PASS**

## 8. S3 Gateway endpoint validation

Verified:

- Endpoint type: Gateway.
- Service: `com.amazonaws.ap-southeast-1.s3`.
- Endpoint state: Available.
- Associated with application route tables A and B.
- Associated with database route tables A and B.
- S3 prefix-list routes active in all four private route tables.

**Result: PASS**

## 9. EC2 validation

Two Amazon Linux 2023 EC2 instances were deployed in separate private application subnets.

| Check | Expected result | Result |
|---|---|---|
| Instance placement | Private application subnets | PASS |
| Public IPv4 | None | PASS |
| Root volume | Encrypted gp3 | PASS |
| IMDS | IMDSv2 required | PASS |
| Systems Manager | Both instances online | PASS |
| Nginx service | Active | PASS |
| Application port | TCP 8080 | PASS |
| Health endpoint | HTTP 200 | PASS |
| PostgreSQL client | Client installed, no server package | PASS |

Systems Manager was used for remote validation without opening SSH access.

## 10. Application Load Balancer validation

Verified:

- ALB state is active.
- ALB is internet-facing.
- ALB is deployed across both public subnets.
- Listener uses HTTP port 80.
- Target group forwards to TCP 8080.
- Health check path is `/health`.
- Both EC2 targets are healthy.

### HTTP tests

| Request | Expected result | Observed result |
|---|---|---|
| `/health` | HTTP 200 | HTTP 200 |
| `/` | HTTP 200 | HTTP 200 |
| Six repeated `/health` requests | HTTP 200 each | Six HTTP 200 responses |

Example validation command:

```powershell
$albDns = terraform output -raw alb_dns_name

curl.exe -i "http://$albDns/health"
curl.exe -i "http://$albDns/"
```

The repeated successful requests confirm that the ALB serves the application health endpoint. They do not independently prove which target handled each request.

**Result: PASS**

## 11. RDS validation

Verified:

| Check | Expected result | Result |
|---|---|---|
| RDS status | Available | PASS |
| Engine | PostgreSQL 18.3 | PASS |
| Storage encryption | Enabled | PASS |
| Public accessibility | Disabled | PASS |
| Deployment | Single-AZ | PASS |
| Backup retention | 7 days | PASS |
| Deletion protection | Enabled | PASS |
| Database subnet group | Both isolated database subnets | PASS |
| Database SG ingress | TCP 5432 from application SG only | PASS |

## 12. Database connectivity and TLS validation

From both application EC2 instances, Systems Manager was used to test:

- DNS resolution of the RDS endpoint.
- TCP connectivity to port 5432.
- TLS handshake with the RDS endpoint.
- Certificate-chain validation using the Amazon RDS CA bundle.
- Hostname verification against the RDS endpoint.

Observed TLS details:

| Property | Observed value |
|---|---|
| TLS version | TLS 1.3 |
| Cipher | TLS_AES_256_GCM_SHA384 |
| Certificate verification | OK |
| Hostname verification | Successful |

An authenticated PostgreSQL test was executed from both instances using the RDS-managed credential retrieved through the