# =============================================================================
# Install-Sysmon.ps1
# Assignment: Adversary Emulation & Detection Lab
#
# Downloads and installs Sysmon with the SwiftOnSecurity baseline config.
# Run on the Windows Server VM (PowerShell as Administrator).
#
# Usage:
#   Set-ExecutionPolicy Bypass -Scope Process -Force
#   .\Install-Sysmon.ps1
# =============================================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"
$SysmonDir    = "C:\Sysmon"
$SysmonZip    = "$SysmonDir\Sysmon.zip"
$SysmonExe    = "$SysmonDir\Sysmon64.exe"
$ConfigFile   = "$SysmonDir\sysmonconfig.xml"

Write-Host "========================================"  -ForegroundColor Cyan
Write-Host "  Installing Sysmon"                       -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# ── Create directory ──────────────────────────────────────────────────────────
if (-not (Test-Path $SysmonDir)) {
    New-Item -ItemType Directory -Path $SysmonDir | Out-Null
    Write-Host "[*] Created: $SysmonDir"
}

# ── Download Sysmon ───────────────────────────────────────────────────────────
Write-Host "[1] Downloading Sysmon from Microsoft Sysinternals ..."
$SysmonUrl = "https://download.sysinternals.com/files/Sysmon.zip"
Invoke-WebRequest -Uri $SysmonUrl -OutFile $SysmonZip -UseBasicParsing
Expand-Archive -Path $SysmonZip -DestinationPath $SysmonDir -Force
Write-Host "    Extracted to: $SysmonDir"

# ── Download SwiftOnSecurity config ──────────────────────────────────────────
Write-Host ""
Write-Host "[2] Downloading SwiftOnSecurity Sysmon config ..."
$ConfigUrl = "https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml"
Invoke-WebRequest -Uri $ConfigUrl -OutFile $ConfigFile -UseBasicParsing
Write-Host "    Config saved: $ConfigFile"

# ── Install Sysmon ────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "[3] Installing Sysmon with config ..."

# Check if already installed
$sysmonService = Get-Service -Name "Sysmon64" -ErrorAction SilentlyContinue
if ($sysmonService) {
    Write-Host "    Sysmon already installed — updating config ..."
    & $SysmonExe -c $ConfigFile
} else {
    & $SysmonExe -accepteula -i $ConfigFile
}

Write-Host "    ✅ Sysmon installed successfully"

# ── Verify ─────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "[4] Verifying Sysmon service ..."
$svc = Get-Service -Name "Sysmon64" -ErrorAction SilentlyContinue
if ($svc -and $svc.Status -eq "Running") {
    Write-Host "    ✅ Sysmon64 service: Running" -ForegroundColor Green
} else {
    Write-Host "    ⚠️  Sysmon service not running — check Event Viewer" -ForegroundColor Red
}

# ── Verify Event Viewer path ─────────────────────────────────────────────────
Write-Host ""
Write-Host "[5] Verify logs in Event Viewer:"
Write-Host "    Applications and Services Logs"
Write-Host "    → Microsoft → Windows → Sysmon → Operational"

Write-Host ""
Write-Host "    Key Sysmon Event IDs to monitor:" -ForegroundColor Cyan
$events = @{
    "1"  = "Process Create"
    "3"  = "Network Connection"
    "5"  = "Process Terminated"
    "7"  = "Image Loaded (DLL)"
    "8"  = "CreateRemoteThread (injection)"
    "10" = "ProcessAccess (LSASS dump)"
    "11" = "FileCreate"
    "12" = "Registry Object Added/Deleted"
    "13" = "Registry Value Set"
    "22" = "DNS Query"
}
foreach ($id in ($events.Keys | Sort-Object {[int]$_})) {
    Write-Host "    Event $id : $($events[$id])"
}

Write-Host ""
Write-Host "Sysmon installation complete." -ForegroundColor Green
Write-Host "Next: Run Run-AllAtomicTests.ps1 to generate detection events."
