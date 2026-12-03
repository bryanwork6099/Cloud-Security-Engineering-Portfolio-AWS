[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$Region = "ap-southeast-1"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$EvidenceDir = Join-Path $ProjectRoot "evidence\cli"
$EvidenceFile = Join-Path $EvidenceDir "aws-infrastructure-evidence.txt"

New-Item -ItemType Directory -Path $EvidenceDir -Force | Out-Null

function Get-TerraformOutput {
    param([Parameter(Mandatory)][string]$Name)

    $value = & terraform output -raw $Name 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to read required Terraform output: $Name"
    }

    return ([string]$value).Trim()
}

function Protect-EvidenceText {
    param([AllowEmptyString()][string]$Text)

    if ([string]::IsNullOrEmpty($Text)) {
        return $Text
    }

    # Replace IAM principal identity before replacing account numbers.
    $Text = [regex]::Replace(
        $Text,
        '(?i)(arn:aws:iam::)\d{12}:(user|role)/[^\s,]+',
        '$1<ACCOUNT-ID>:$2/<IAM-USER>'
    )

    # Replace any remaining 12-digit AWS account identifiers.
    $Text = [regex]::Replace($Text, '\b\d{12}\b', '<ACCOUNT-ID>')

    # Replace common AWS resource identifiers.
    $resourcePattern = '(?i)\b(vpc|subnet|sg|i|nat|igw|rtb|acl|eni|vol|vpce|fl|eipalloc|eipassoc|tgw|pcx|lt|ami|snap|dbi|fs|pl)-[0-9a-f]{8,}\b'
    $Text = [regex]::Replace($Text, $resourcePattern, '<AWS-RESOURCE-ID>')

    # Replace standalone IPv4 addresses while preserving CIDR notation.
    $ipPattern = '(?<![\d.])(?:\d{1,3}\.){3}\d{1,3}(?![\d./])'
    $Text = [regex]::Replace($Text, $ipPattern, '<IP-ADDRESS>')

    # Replace AWS service DNS names if any unexpectedly appear.
    $Text = [regex]::Replace(
        $Text,
        '(?i)\b[A-Za-z0-9.-]+\.amazonaws\.com\b',
        '<AWS-DNS-NAME>'
    )

    # Replace common secret ARN fragments if unexpectedly present.
    $Text = [regex]::Replace(
        $Text,
        '(?i)arn:aws:secretsmanager:[^\s,]+',
        '<REDACTED-SECRET-ARN>'
    )

    return $Text
}

$script:Evidence = [System.Text.StringBuilder]::new()

function Add-EvidenceSection {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string[]]$Arguments
    )

    [void]$script:Evidence.AppendLine("")
    [void]$script:Evidence.AppendLine(("=" * 78))
    [void]$script:Evidence.AppendLine($Title)
    [void]$script:Evidence.AppendLine(("=" * 78))

    try {
        $rawOutput = & aws @Arguments --region $Region 2>&1 | Out-String
        $commandExitCode = $LASTEXITCODE

        $safeOutput = Protect-EvidenceText -Text $rawOutput.TrimEnd()

        if ($commandExitCode -eq 0) {
            [void]$script:Evidence.AppendLine($safeOutput)
            Write-Host "PASS: $Title" -ForegroundColor Green
        }
        else {
            [void]$script:Evidence.AppendLine("COMMAND FAILED (exit code $commandExitCode)")
            [void]$script:Evidence.AppendLine($safeOutput)
            Write-Host "WARN: $Title (exit code $commandExitCode)" -ForegroundColor Yellow
        }
    }
    catch {
        $errorDetails = $_.ToString()

        if ([string]::IsNullOrWhiteSpace($errorDetails)) {
            $errorDetails = $_.Exception.GetType().FullName
        }

        $safeError = Protect-EvidenceText -Text $errorDetails
        [void]$script:Evidence.AppendLine("COLLECTION ERROR: $safeError")
        Write-Host "WARN: $Title" -ForegroundColor Yellow
    }
}

Write-Host "`n=== PROJECT 02 SANITIZED EVIDENCE COLLECTION ===" -ForegroundColor Cyan
Write-Host "Region: $Region"
Write-Host "No infrastructure changes will be made."

# Read only the Terraform outputs needed to identify the deployed resources.
# These values remain in memory and are never written to the evidence file.
$vpcId = Get-TerraformOutput -Name "vpc_id"
$albArn = Get-TerraformOutput -Name "alb_arn"
$targetGroupArn = Get-TerraformOutput -Name "alb_target_group_arn"
$dbIdentifier = Get-TerraformOutput -Name "database_instance_id"

$instanceOutput = & terraform output -json compute_instance_ids 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Unable to read Terraform compute_instance_ids output."
}
$instanceMap = $instanceOutput | ConvertFrom-Json
$instanceIds = @($instanceMap.PSObject.Properties | ForEach-Object { [string]$_.Value })

if ([string]::IsNullOrWhiteSpace($vpcId) -or
    [string]::IsNullOrWhiteSpace($albArn) -or
    [string]::IsNullOrWhiteSpace($targetGroupArn) -or
    [string]::IsNullOrWhiteSpace($dbIdentifier) -or
    $instanceIds.Count -lt 1) {
    throw "One or more required Terraform outputs are missing."
}

[void]$script:Evidence.AppendLine("AWS CLOUD SECURITY ENGINEERING PORTFOLIO")
[void]$script:Evidence.AppendLine("Project: VPC Infrastructure as Code")
[void]$script:Evidence.AppendLine("Evidence collection date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
[void]$script:Evidence.AppendLine("Region: $Region")
[void]$script:Evidence.AppendLine("Collection mode: Read-only AWS CLI")
[void]$script:Evidence.AppendLine("Sanitization: account IDs, resource IDs, IAM identity, IP addresses and DNS names redacted.")

Add-EvidenceSection -Title "1. VPC CONFIGURATION" -Arguments @(
    "ec2", "describe-vpcs",
    "--vpc-ids", $vpcId,
    "--query", "Vpcs[].{CIDR:CidrBlock,State:State,Default:IsDefault,Tenancy:InstanceTenancy}",
    "--output", "table"
)

Add-EvidenceSection -Title "2. SUBNET CONFIGURATION" -Arguments @(
    "ec2", "describe-subnets",
    "--filters", "Name=vpc-id,Values=$vpcId",
    "--query", "Subnets[].{CIDR:CidrBlock,AZ:AvailabilityZone,State:State,MapPublicIP:MapPublicIpOnLaunch,AvailableIPs:AvailableIpAddressCount}",
    "--output", "table"
)

Add-EvidenceSection -Title "3. ROUTE TABLES" -Arguments @(
    "ec2", "describe-route-tables",
    "--filters", "Name=vpc-id,Values=$vpcId",
    "--query", "RouteTables[].{Routes:Routes[].{Destination:DestinationCidrBlock,PrefixList:DestinationPrefixListId,State:State,Gateway:GatewayId,NAT:NatGatewayId},Associations:Associations[].SubnetId}",
    "--output", "json"
)

Add-EvidenceSection -Title "4. SECURITY GROUP RULES" -Arguments @(
    "ec2", "describe-security-groups",
    "--filters", "Name=vpc-id,Values=$vpcId",
    "--query", "SecurityGroups[].{Name:GroupName,Description:Description,Ingress:IpPermissions[].{Protocol:IpProtocol,FromPort:FromPort,ToPort:ToPort,IPv4:IpRanges[].CidrIp,SourceGroups:UserIdGroupPairs[].GroupId},Egress:IpPermissionsEgress[].{Protocol:IpProtocol,FromPort:FromPort,ToPort:ToPort,IPv4:IpRanges[].CidrIp,DestinationGroups:UserIdGroupPairs[].GroupId}}",
    "--output", "json"
)

Add-EvidenceSection -Title "5. NETWORK ACL RULES" -Arguments @(
    "ec2", "describe-network-acls",
    "--filters", "Name=vpc-id,Values=$vpcId",
    "--query", "NetworkAcls[].{Default:IsDefault,Associations:Associations[].SubnetId,Entries:Entries[].{Rule:RuleNumber,Egress:Egress,Protocol:Protocol,Action:RuleAction,CIDR:CidrBlock,PortRange:PortRange}}",
    "--output", "json"
)

Add-EvidenceSection -Title "6. VPC FLOW LOGS" -Arguments @(
    "ec2", "describe-flow-logs",
    "--filter", "Name=resource-id,Values=$vpcId",
    "--query", "FlowLogs[].{Status:DeliverLogsStatus,Traffic:TrafficType,DestinationType:LogDestinationType,LogGroup:LogGroupName,AggregationSeconds:MaxAggregationInterval,DeliverLogsError:DeliverLogsErrorMessage}",
    "--output", "json"
)

Add-EvidenceSection -Title "7. S3 GATEWAY ENDPOINT" -Arguments @(
    "ec2", "describe-vpc-endpoints",
    "--filters", "Name=vpc-id,Values=$vpcId",
    "--query", "VpcEndpoints[].{Service:ServiceName,Type:VpcEndpointType,State:State,PrivateDNS:PrivateDnsEnabled,RouteTableCount:length(RouteTableIds)}",
    "--output", "table"
)

$ec2Arguments = @(
    "ec2",
    "describe-instances",
    "--instance-ids"
) + @(
    $instanceIds | ForEach-Object { [string]$_ }
) + @(
    "--query",
    "Reservations[].Instances[].{Type:InstanceType,State:State.Name,Subnet:SubnetId,Metadata:MetadataOptions.HttpTokens,RootDevice:RootDeviceType}",
    "--output",
    "json"
)

Add-EvidenceSection -Title "8. PRIVATE COMPUTE INSTANCES" -Arguments $ec2Arguments

$ssmInstanceFilter = "Key=InstanceIds,Values=$($instanceIds -join ',')"

Add-EvidenceSection -Title "9. PROJECT 02 SSM MANAGED INSTANCE STATUS" -Arguments @(
    "ssm", "describe-instance-information",
    "--filters", $ssmInstanceFilter,
    "--query", "InstanceInformationList[].{PingStatus:PingStatus,Platform:PlatformName,PlatformVersion:PlatformVersion,AgentVersion:AgentVersion,ResourceType:ResourceType}",
    "--output", "table"
)

Add-EvidenceSection -Title "10. RDS DATABASE CONFIGURATION" -Arguments @(
    "rds", "describe-db-instances",
    "--db-instance-identifier", $dbIdentifier,
    "--query", "DBInstances[].{Engine:Engine,EngineVersion:EngineVersion,Class:DBInstanceClass,Status:DBInstanceStatus,Storage:AllocatedStorage,StorageType:StorageType,Encrypted:StorageEncrypted,PubliclyAccessible:PubliclyAccessible,MultiAZ:MultiAZ,BackupRetentionDays:BackupRetentionPeriod,DeletionProtection:DeletionProtection,Port:Endpoint.Port}",
    "--output", "json"
)

Add-EvidenceSection -Title "11. APPLICATION LOAD BALANCER" -Arguments @(
    "elbv2", "describe-load-balancers",
    "--load-balancer-arns", $albArn,
    "--query", "LoadBalancers[].{Type:Type,Scheme:Scheme,State:State.Code,IPType:IpAddressType,AZCount:length(AvailabilityZones)}",
    "--output", "table"
)

Add-EvidenceSection -Title "12. LOAD BALANCER LISTENERS" -Arguments @(
    "elbv2", "describe-listeners",
    "--load-balancer-arn", $albArn,
    "--query", "Listeners[].{Protocol:Protocol,Port:Port,DefaultActions:DefaultActions[].Type}",
    "--output", "json"
)

Add-EvidenceSection -Title "13. TARGET GROUP HEALTH" -Arguments @(
    "elbv2", "describe-target-health",
    "--target-group-arn", $targetGroupArn,
    "--query", "TargetHealthDescriptions[].{Port:Target.Port,State:TargetHealth.State,Reason:TargetHealth.Reason,Description:TargetHealth.Description}",
    "--output", "table"
)

# Write only sanitized evidence to disk.
$finalText = Protect-EvidenceText -Text $script:Evidence.ToString()

[System.IO.File]::WriteAllText(
    $EvidenceFile,
    $finalText,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host "`n=== COLLECTION SCRIPT FINISHED ===" -ForegroundColor Cyan
Write-Host "Evidence file: $EvidenceFile"
Write-Host "File size: $((Get-Item $EvidenceFile).Length) bytes"
Write-Host "Review the evidence before committing it."
