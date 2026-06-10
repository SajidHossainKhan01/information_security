# Assignment — MITRE ATT&CK Technique Mapping

## ATT&CK Navigator Coverage

```
Tactic              Techniques Covered
────────────────────────────────────────────────────────────────
Execution           ██████████  T1059.001 — PowerShell
Persistence         ██████████  T1053.005 — Scheduled Task
Privilege Escalation██████░░░░  T1053.005 (also covers PrivEsc)
Defense Evasion     ██████████  T1218.005 (MSHTA), T1112 (Registry)
Credential Access   ██████████  T1003.001 — LSASS Memory
Discovery           ░░░░░░░░░░  Not covered
Lateral Movement    ░░░░░░░░░░  Not covered
Collection          ░░░░░░░░░░  Not covered
Command & Control   ░░░░░░░░░░  Not covered
Exfiltration        ░░░░░░░░░░  Not covered
Impact              ░░░░░░░░░░  Not covered
```

---

## Detailed Mapping Table

| ATT&CK ID | Name | Tactic | Subtechnique | Tool Used | Sysmon Event | SPL Query |
|-----------|------|--------|-------------|-----------|-------------|-----------|
| T1053.005 | Scheduled Task | Persistence / Privilege Escalation | Scheduled Task/Job | `schtasks.exe` | Event ID 1 | t1053_scheduled_task.spl |
| T1218.005 | MSHTA | Defense Evasion | System Binary Proxy Execution | `mshta.exe` | Event ID 1 | t1218_mshta.spl |
| T1003.001 | LSASS Memory | Credential Access | OS Credential Dumping | `procdump` / `comsvcs` | Event ID 10 | t1003_lsass_dump.spl |
| T1059.001 | PowerShell | Execution | Command and Scripting Interpreter | `powershell.exe` | Event ID 1 | t1059_powershell.spl |
| T1112 | Modify Registry | Defense Evasion | — | `reg.exe` / `regedit` | Event ID 13 | t1112_registry.spl |

---

## Sysmon Event ID Reference

| Event ID | Name | What It Captures |
|----------|------|-----------------|
| 1 | Process Create | Every new process: image path, command line, parent, user, hashes |
| 3 | Network Connection | Outbound TCP/UDP: source/dest IP, port, process |
| 5 | Process Terminated | PID, image, duration |
| 7 | Image Loaded | DLL loads: useful for detecting DLL injection |
| 8 | CreateRemoteThread | Thread injection into another process |
| 10 | ProcessAccess | One process opening a handle to another (LSASS dump detection) |
| 11 | FileCreate | File creation events |
| 12 | Registry Object | Registry key created or deleted |
| 13 | Registry Value Set | Registry value written |
| 14 | Registry Renamed | Registry key or value renamed |
| 22 | DNS Query | DNS lookups: detect C2 domain communication |

---

## Kill Chain Mapping

```
Cyber Kill Chain Phase    ATT&CK Coverage in This Lab
──────────────────────────────────────────────────────────────
Reconnaissance            ✗ Not covered
Weaponisation             ✗ Not covered
Delivery                  ✗ Not covered
Exploitation              ✗ Not covered
Installation              ✅ T1053.005 (Scheduled Task persistence)
                          ✅ T1112     (Registry Run key persistence)
Command & Control         ✅ T1059.001 (PowerShell download cradle)
                          ✅ T1218.005 (MSHTA proxy execution)
Actions on Objectives     ✅ T1003.001 (Credential dumping)
```

---

## Detection Logic Summary

### Why these techniques are commonly used by real attackers

**T1053.005 — Scheduled Task**
> Used in APT campaigns including APT29 (Cozy Bear) and FIN6. Tasks survive reboots and run under SYSTEM context, making them extremely persistent.

**T1218.005 — MSHTA**
> Favoured by Lazarus Group and various commodity malware loaders. The `mshta.exe` binary is signed by Microsoft, so many application whitelisting solutions allow it by default.

**T1003.001 — LSASS Memory**
> Core technique of Mimikatz and used by nearly every ransomware operator for lateral movement. LSASS holds NTLM hashes and Kerberos tickets for all logged-in users.

**T1059.001 — PowerShell**
> The single most abused technique in Windows environments. Living-off-the-land: no new binary needed. PowerShell can download, execute in memory, and cover its tracks.

**T1112 — Modify Registry**
> Used to disable Windows Defender (`DisableAntiSpyware`), add autorun entries (`HKLM\...\Run`), and store encrypted C2 configuration.

---

## References

- [MITRE ATT&CK T1053.005](https://attack.mitre.org/techniques/T1053/005/)
- [MITRE ATT&CK T1218.005](https://attack.mitre.org/techniques/T1218/005/)
- [MITRE ATT&CK T1003.001](https://attack.mitre.org/techniques/T1003/001/)
- [MITRE ATT&CK T1059.001](https://attack.mitre.org/techniques/T1059/001/)
- [MITRE ATT&CK T1112](https://attack.mitre.org/techniques/T1112/)
- [Atomic Red Team GitHub](https://github.com/redcanaryco/atomic-red-team)
- [Sysmon by Sysinternals](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)
- [SwiftOnSecurity Sysmon Config](https://github.com/SwiftOnSecurity/sysmon-config)
