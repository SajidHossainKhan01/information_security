# =============================================================================
# Run-AllAtomicTests.ps1
# Assignment: Adversary Emulation & Detection Lab
#
# Installs Atomic Red Team and runs all five ATT&CK technique simulations.
# Run this on the Windows Server VM (with Wazuh agent + Sysmon installed).
#
# Usage (PowerShell as Administrator):
#   Set-ExecutionPolicy Bypass -Scope Process -Force
#   .\Run-AllAtomicTests.ps1
#
# ⚠️  Run ONLY in an isolated lab VM — never on production systems
# =============================================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "Continue"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Adversary Emulation Lab — Atomic Red Team" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# ── Step 1: Install Atomic Red Team ──────────────────────────────────────────
Write-Host "[1] Installing Atomic Red Team modules ..." -ForegroundColor Yellow

# Trust PSGallery if needed
if ((Get-PSRepository -Name "PSGallery").InstallationPolicy -ne "Trusted") {
    Set-PSRepository -Name "PSGallery" -InstallationPolicy Trusted
}

# Install required modules
$modules = @("invoke-atomicredteam", "powershell-yaml")
foreach ($mod in $modules) {
    if (-not (Get-Module -ListAvailable -Name $mod)) {
        Write-Host "  Installing $mod ..."
        Install-Module -Name $mod -Scope CurrentUser -Force -AllowClobber
    } else {
        Write-Host "  $mod already installed."
    }
}

# Import the module
Import-Module invoke-atomicredteam -Force
Write-Host "  Atomic Red Team ready." -ForegroundColor Green

# ── Step 2: Download Atomics folder ──────────────────────────────────────────
Write-Host ""
Write-Host "[2] Checking Atomics folder ..." -ForegroundColor Yellow

$AtomicsPath = "C:\AtomicRedTeam\atomics"
if (-not (Test-Path $AtomicsPath)) {
    Write-Host "  Downloading Atomics folder ..."
    Invoke-Expression (Invoke-WebRequest `
        "https://raw.githubusercontent.com/redcanaryco/invoke-atomicredteam/master/install-atomicredteam.ps1" `
        -UseBasicParsing).Content
} else {
    Write-Host "  Atomics folder found: $AtomicsPath"
}

# ── Step 3: Run each technique ────────────────────────────────────────────────
Write-Host ""
Write-Host "[3] Running ATT&CK technique simulations ..." -ForegroundColor Yellow
Write-Host "    (Generating Sysmon events for Splunk detection)" -ForegroundColor Gray
Write-Host ""

$techniques = @(
    @{ ID = "T1053.005"; Name = "Scheduled Task — Persistence";          Tactic = "Persistence" },
    @{ ID = "T1218.005"; Name = "MSHTA — Defense Evasion";               Tactic = "Defense Evasion" },
    @{ ID = "T1003.001"; Name = "LSASS Memory Dump — Credential Access"; Tactic = "Credential Access" },
    @{ ID = "T1059.001"; Name = "PowerShell Download — Execution";       Tactic = "Execution" },
    @{ ID = "T1112";     Name = "Registry Modification — Defense Evasion"; Tactic = "Defense Evasion" }
)

foreach ($t in $techniques) {
    Write-Host "  ──────────────────────────────────────────────────────" -ForegroundColor DarkGray
    Write-Host "  Technique : $($t.ID) — $($t.Name)" -ForegroundColor Cyan
    Write-Host "  Tactic    : $($t.Tactic)" -ForegroundColor Gray
    Write-Host ""

    try {
        # Show what the test will do before running
        Invoke-AtomicTest $t.ID -ShowDetails

        Write-Host ""
        Write-Host "  Executing ..." -ForegroundColor Yellow
        Invoke-AtomicTest $t.ID -TimeoutSeconds 60

        Write-Host "  ✅ $($t.ID) executed successfully" -ForegroundColor Green
    }
    catch {
        Write-Host "  ⚠️  $($t.ID) encountered an error: $($_.Exception.Message)" -ForegroundColor Red
    }

    # Brief pause so Sysmon can capture events before next test
    Start-Sleep -Seconds 5
    Write-Host ""
}

# ── Step 4: Cleanup ───────────────────────────────────────────────────────────
Write-Host "[4] Cleaning up test artifacts ..." -ForegroundColor Yellow
foreach ($t in $techniques) {
    try {
        Invoke-AtomicTest $t.ID -Cleanup -TimeoutSeconds 30 2>$null
        Write-Host "  Cleaned: $($t.ID)"
    }
    catch {
        Write-Host "  Skipped cleanup: $($t.ID)"
    }
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  All techniques executed. Check Splunk for detections." -ForegroundColor Green
Write-Host "  Search: index=main sourcetype=XmlWinEventLog:*Sysmon*" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
