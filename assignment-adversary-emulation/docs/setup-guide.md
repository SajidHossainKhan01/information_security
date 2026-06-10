# Assignment — Adversary Emulation & Detection Lab: Setup Guide

## Overview

This assignment simulates five real-world adversary techniques from the MITRE ATT&CK framework using Atomic Red Team on a Windows Server VM, then detects every attack using custom Splunk SPL queries on Sysmon logs.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Lab Network (NAT)                        │
│                                                             │
│  ┌──────────────────────────┐  ┌──────────────────────────┐ │
│  │  Linux VM (Splunk SIEM)  │  │  Windows Server 2019     │ │
│  │                          │  │                          │ │
│  │  • Splunk Enterprise     │◄─│  • Sysmon (telemetry)    │ │
│  │    Port 8000 (UI)        │  │  • Splunk UF (forwarder) │ │
│  │    Port 9997 (receiver)  │  │  • Atomic Red Team       │ │
│  │                          │  │    (attack simulator)    │ │
│  └──────────────────────────┘  └──────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

---

## Step 1 — Windows Server: Install Sysmon

Sysmon generates rich telemetry for every process, network connection, registry change, and file creation — far more detail than standard Windows event logs.

```powershell
# Run as Administrator
Set-ExecutionPolicy Bypass -Scope Process -Force
.\attack-scripts\Install-Sysmon.ps1
```

**Verify:**
```
Event Viewer → Applications and Services Logs
→ Microsoft → Windows → Sysmon → Operational
```

---

## Step 2 — Windows Server: Configure Splunk Universal Forwarder

The forwarder ships Sysmon logs from Windows to the Splunk server on Linux.

Edit `C:\Program Files\SplunkUniversalForwarder\etc\system\local\inputs.conf`:

```ini
[WinEventLog://Microsoft-Windows-Sysmon/Operational]
index = main
disabled = false
renderXml = true
source = XmlWinEventLog:Microsoft-Windows-Sysmon/Operational
```

Restart the forwarder:
```powershell
Restart-Service SplunkForwarder
```

---

## Step 3 — Linux: Verify Logs Arriving in Splunk

```splunk
index=main sourcetype="XmlWinEventLog:Microsoft-Windows-Sysmon/Operational"
| head 5
```

If events appear, the pipeline is working.

---

## Step 4 — Windows Server: Run the Attack Simulations

```powershell
# Run as Administrator
Set-ExecutionPolicy Bypass -Scope Process -Force
.\attack-scripts\Run-AllAtomicTests.ps1
```

This will run all five techniques sequentially, with a 5-second pause between each to allow Sysmon event capture.

### Individual technique execution

```powershell
# Run a single technique
Invoke-AtomicTest T1053.005   # Scheduled Task
Invoke-AtomicTest T1218.005   # MSHTA
Invoke-AtomicTest T1003.001   # LSASS Dump
Invoke-AtomicTest T1059.001   # PowerShell Download
Invoke-AtomicTest T1112        # Registry Modification

# Show details without running
Invoke-AtomicTest T1053.005 -ShowDetails

# Clean up after each test
Invoke-AtomicTest T1053.005 -Cleanup
```

---

## Step 5 — Splunk: Run Detection Queries

For each technique, copy the corresponding `.spl` file content into the Splunk search bar:

| Technique | File | Key Field to Check |
|-----------|------|--------------------|
| T1053.005 | [t1053_scheduled_task.spl](../splunk-queries/t1053_scheduled_task.spl) | `Image` contains `schtasks.exe` |
| T1218.005 | [t1218_mshta.spl](../splunk-queries/t1218_mshta.spl) | `Image` contains `mshta.exe` |
| T1003.001 | [t1003_lsass_dump.spl](../splunk-queries/t1003_lsass_dump.spl) | `TargetImage` = `lsass.exe`, EventCode=10 |
| T1059.001 | [t1059_powershell.spl](../splunk-queries/t1059_powershell.spl) | PowerShell with bypass/download flags |
| T1112 | [t1112_registry.spl](../splunk-queries/t1112_registry.spl) | `TargetObject` = Run key / Defender |

---

## Technique Details

### T1053.005 — Scheduled Task

| Field | Value |
|-------|-------|
| MITRE ID | T1053.005 |
| Tactic | Persistence, Privilege Escalation |
| Sysmon Event | 1 (Process Create) |
| Indicator | `schtasks.exe` with `/create` flag |
| Why it works | Scheduled tasks survive reboots — malware registers a task to re-execute after every login |

### T1218.005 — MSHTA

| Field | Value |
|-------|-------|
| MITRE ID | T1218.005 |
| Tactic | Defense Evasion |
| Sysmon Event | 1 (Process Create) |
| Indicator | `mshta.exe` executing remote URL or local .hta |
| Why it works | `mshta.exe` is a signed Microsoft binary — bypasses application whitelisting |

### T1003.001 — LSASS Memory Dump

| Field | Value |
|-------|-------|
| MITRE ID | T1003.001 |
| Tactic | Credential Access |
| Sysmon Event | 10 (Process Access) |
| Indicator | Any process opening `lsass.exe` with read access (0x1010+) |
| Why it works | LSASS holds all logged-in user credentials in memory |

### T1059.001 — PowerShell

| Field | Value |
|-------|-------|
| MITRE ID | T1059.001 |
| Tactic | Execution |
| Sysmon Event | 1 (Process Create) |
| Indicator | `powershell.exe` with `-Bypass`, `-Hidden`, `-enc`, `IEX`, `DownloadString` |
| Why it works | PowerShell is pre-installed, powerful, and can load code entirely in memory |

### T1112 — Registry Modification

| Field | Value |
|-------|-------|
| MITRE ID | T1112 |
| Tactic | Defense Evasion |
| Sysmon Event | 13 (Registry Value Set) |
| Indicator | Writes to `CurrentVersion\Run`, `Windows Defender`, `Winlogon` keys |
| Why it works | Persistence via Run keys; disabling Defender removes detection capability |

---

## Troubleshooting

| Problem | Solution |
|---------|---------|
| No Sysmon events in Splunk | Check `inputs.conf` is correct; restart UF: `Restart-Service SplunkForwarder` |
| Atomic test fails | Run PowerShell as Administrator; check `Invoke-AtomicTest T1053.005 -ShowDetails` |
| Splunk search returns 0 results | Verify `index=main`; check time range (set to "Last 15 minutes") |
| LSASS test blocked by Defender | Temporarily disable Windows Defender for the lab: `Set-MpPreference -DisableRealtimeMonitoring $true` |
