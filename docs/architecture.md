# Lab Architecture

## Network Diagram

```
┌──────────────────────────────────────────────────────────────────────┐
│                     VMware Workstation — NAT Network                 │
│                        Subnet: 192.168.66.0/24                      │
│                                                                      │
│  ┌───────────────────────────────────┐                              │
│  │    Linux VM — SIEM / Crypto Lab   │                              │
│  │    Kali Linux 2024 / Ubuntu 22.04 │                              │
│  │    IP: 192.168.66.3               │                              │
│  │                                   │                              │
│  │  ┌──────────────┐  ┌───────────┐  │                              │
│  │  │    Splunk    │  │  OpenSSL  │  │                              │
│  │  │  Enterprise  │  │  Lab 2/3  │  │                              │
│  │  │  :8000 (UI)  │  └───────────┘  │                              │
│  │  │  :9997 (recv)│  ┌───────────┐  │                              │
│  │  └──────┬───────┘  │John/Hash- │  │                              │
│  │         │          │cat/Hydra  │  │                              │
│  │         │          │  Lab 4    │  │                              │
│  │         │          └───────────┘  │                              │
│  └─────────┼─────────────────────────┘                              │
│            │ Splunk Universal Forwarder (:9997)                     │
│            │                                                         │
│  ┌─────────┼─────────────────────────┐                              │
│  │    Windows Server 2019            │                              │
│  │    IP: 192.168.66.X               │                              │
│  │                                   │                              │
│  │  ┌──────────────┐  ┌───────────┐  │                              │
│  │  │    Sysmon    │  │  Atomic   │  │                              │
│  │  │  (telemetry) │  │ Red Team  │  │                              │
│  │  └──────────────┘  │ (attacks) │  │                              │
│  │  ┌──────────────┐  └───────────┘  │                              │
│  │  │  Splunk UF   │                 │                              │
│  │  │  (forwarder) │                 │                              │
│  │  └──────────────┘                 │                              │
│  └───────────────────────────────────┘                              │
└──────────────────────────────────────────────────────────────────────┘
```

---

## Component Roles

| Component | Host | Purpose |
|-----------|------|---------|
| Splunk Enterprise | Linux VM | SIEM — indexes and searches all logs |
| Splunk Universal Forwarder | Windows Server | Ships Sysmon logs to Splunk over port 9997 |
| Sysmon | Windows Server | Kernel-level telemetry for all process/network/registry events |
| Atomic Red Team | Windows Server | Simulates real ATT&CK techniques in a controlled manner |
| OpenSSL | Linux VM | Symmetric / asymmetric crypto, TLS inspection (Labs 2 & 3) |
| John the Ripper | Linux VM | CPU-based password cracker (Lab 4) |
| Hashcat | Linux VM | GPU-accelerated hash cracker (Lab 4) |
| Hydra | Linux VM | Network protocol brute-force tool (Lab 4) |
| VeraCrypt | Linux VM | Full-disk and container encryption (Lab 4) |
| sslscan / sslyze | Linux VM | TLS configuration auditing (Lab 2) |

---

## Data Flow

```
[Windows Server]
  Sysmon → Windows Event Log
  Windows Event Log → Splunk Universal Forwarder
  Splunk UF → TCP 9997 → Splunk Enterprise (Linux)
  Splunk Enterprise → Elasticsearch index → Kibana dashboard
```

---

## VM Specifications

| VM | OS | vCPU | RAM | Disk | Role |
|----|-----|------|-----|------|------|
| Linux SIEM | Kali / Ubuntu 22.04 | 2 | 4 GB | 50 GB | SIEM, Crypto Labs |
| Windows Server | Windows Server 2019 | 2 | 4 GB | 60 GB | Target / Attack Sim |

---

## Port Reference

| Service | Port | Protocol | Direction |
|---------|------|---------|-----------|
| Splunk Web UI | 8000 | TCP/HTTP | Client → Linux VM |
| Splunk Forwarder Receiver | 9997 | TCP | Windows → Linux VM |
| Splunk REST API | 8089 | TCP/HTTPS | Internal |
| SSH | 22 | TCP | Admin → Linux VM |
| RDP | 3389 | TCP | Admin → Windows VM |
