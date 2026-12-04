[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Resolve project and repository directories.
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$RepositoryRoot = Split-Path -Parent $ProjectRoot

# Project-specific Python and Checkov executables.
$VenvPython = Join-Path $ProjectRoot ".venv\Scripts\python.exe"

if (-not (Test-Path $VenvPython)) {
    throw "Project Python environment not found: $VenvPython"
}

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$EvidenceDirectory = Join-Path $ProjectRoot "evidence\cli"
$RunDirectory = Join-Path $EvidenceDirectory "run-$Timestamp"

New-Item -ItemType Directory -Path $RunDirectory -Force | Out-Null

$TranscriptPath = Join-Path $RunDirectory "validation-transcript.txt"

$script:Results = @()
$Failed = 0
$TranscriptStarted = $false

function Invoke-EvidenceCheck {
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [scriptblock]$Command
    )

    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "CHECK: $Name" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan

    $SafeName = $Name -replace '[^a-zA-Z0-9_-]', '-'
    $LogPath = Join-Path $RunDirectory "$SafeName.log"

    $ExitCode = 0
    $Status = "PASS"

    # Windows PowerShell 5.1 can interpret native stderr as an error.
    # Temporarily use Continue so normal diagnostic output does not
    # terminate the check. The native exit code determines its result.
    $PreviousErrorActionPreference = $ErrorActionPreference

    try {
        $ErrorActionPreference = "Continue"

        $global:LASTEXITCODE = 0

        & $Command 2>&1 | Tee-Object -FilePath $LogPath

        if ($null -ne $LASTEXITCODE) {
            $ExitCode = $LASTEXITCODE
        }

        if ($ExitCode -ne 0) {
            $Status = "FAIL"
        }
    }
    catch {
        $_ | Out-String | Tee-Object -FilePath $LogPath
        $ExitCode = 1
        $Status = "ERROR"
    }
    finally {
        $ErrorActionPreference = $PreviousErrorActionPreference
    }

    $script:Results += [PSCustomObject]@{
        Check    = $Name
        Status   = $Status
        ExitCode = $ExitCode
    }

    Write-Host "RESULT: $Status (exit code $ExitCode)" -ForegroundColor Yellow
}

try {
    Start-Transcript -Path $TranscriptPath -Force | Out-Null
    $TranscriptStarted = $true

    Write-Host "CI/CD SECURITY PIPELINE - CLI EVIDENCE COLLECTION" -ForegroundColor Green
    Write-Host "Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    Write-Host "Project: $ProjectRoot"
    Write-Host "Python: $VenvPython"
    Write-Host "Checkov: invoked through project Python environment"

    # 1. Application unit tests.
    Set-Location $ProjectRoot

    Invoke-EvidenceCheck "pytest-unit-tests" {
        & $VenvPython -m pytest .\tests -v
    }

    # 2. Gitleaks project directory scan.
    Invoke-EvidenceCheck "gitleaks-clean-scan" {
        gitleaks dir . `
            --config .gitleaks.toml `
            --redact `
            --no-banner
    }

    # 3. Pre-commit configuration validation.
    Set-Location $RepositoryRoot

    Invoke-EvidenceCheck "pre-commit-config-validation" {
        & $VenvPython -m pre_commit validate-config `
            "03-CICD-Security-Pipeline/.pre-commit-config.yaml"
    }

    # 4. Execute the Gitleaks pre-commit hook.
    Invoke-EvidenceCheck "pre-commit-gitleaks-scan" {
        & $VenvPython -m pre_commit run `
            --config "03-CICD-Security-Pipeline/.pre-commit-config.yaml" `
            gitleaks
    }

    # 5. Production and development dependency audits.
    Set-Location $ProjectRoot

    Invoke-EvidenceCheck "pip-audit-production" {
        & $VenvPython -m pip_audit -r requirements.txt
    }

    Invoke-EvidenceCheck "pip-audit-development" {
        & $VenvPython -m pip_audit -r requirements-dev.txt
    }

    # 6. Terraform formatting and validation.
    Invoke-EvidenceCheck "terraform-format-validation" {
        terraform -chdir=terraform fmt -check -recursive
    }

    Invoke-EvidenceCheck "terraform-configuration-validation" {
        terraform -chdir=terraform validate
    }

    # 7. Checkov infrastructure security scan.
    Invoke-EvidenceCheck "checkov-infrastructure-scan" {
        & $VenvPython -c "import sys; from checkov.main import Checkov; sys.argv = ['checkov', '--directory', 'terraform', '--config-file', 'policies/checkov-config/checkov.yaml', '--compact']; sys.exit(Checkov().run())"
    }

    # 8. Semgrep SAST scan through WSL.
    # Convert the Windows project path to WSL format.
    $ProjectWsl = (& wsl.exe wslpath -a "$ProjectRoot" | Out-String).Trim()

    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($ProjectWsl)) {
        throw "Unable to convert Project 03 path to WSL format."
    }

    Invoke-EvidenceCheck "semgrep-sast-scan" {
        wsl.exe --cd "$ProjectWsl" -- `
            /home/innovatus-bryan/.local/bin/semgrep scan `
            --config policies/semgrep-rules/python-security.yml `
            --project-root "$ProjectWsl" `
            --error app tests
    }

    # 9. Preserve the previously validated Checkov JSON report.
    $FinalReport = Join-Path $ProjectRoot "reports\checkov-final.json"

    if (Test-Path $FinalReport) {
        Copy-Item $FinalReport `
            (Join-Path $RunDirectory "checkov-final.json") -Force
    }
    else {
        Write-Warning "Checkov final JSON report was not found."
    }

    # 10. Generate machine-readable validation summary.
    $SummaryPath = Join-Path $RunDirectory "validation-summary.json"

    $script:Results |
        ConvertTo-Json -Depth 4 |
        Set-Content -Path $SummaryPath -Encoding UTF8

    Write-Host "`n=== VALIDATION SUMMARY ===" -ForegroundColor Green

    $script:Results | Format-Table -AutoSize

    $Passed = @($script:Results | Where-Object Status -eq "PASS").Count
    $Failed = @($script:Results | Where-Object Status -ne "PASS").Count

    Write-Host "Passed: $Passed"
    Write-Host "Failed: $Failed"
    Write-Host "Evidence directory: $RunDirectory"
}
finally {
    if ($TranscriptStarted) {
        Stop-Transcript | Out-Null
    }

    Set-Location $RepositoryRoot
}

if ($Failed -gt 0) {
    Write-Error "One or more evidence checks failed. Review the individual logs."
    exit 1
}

Write-Host "`nEvidence collection completed successfully." -ForegroundColor Green
