# InfoSec Lab — Network & Internet Security

> **Practical hands-on security lab covering SIEM, Cryptography, and Adversary Emulation**

[![Platform](https://img.shields.io/badge/Platform-Kali%20Linux%20%7C%20Ubuntu%20%7C%20Windows-informational)]()
[![SIEM](https://img.shields.io/badge/SIEM-Splunk-black?logo=splunk)]()
[![Crypto](https://img.shields.io/badge/Crypto-OpenSSL%20%7C%20RSA%20%7C%20AES-blue)]()
[![RedTeam](https://img.shields.io/badge/Red%20Team-Atomic%20Red%20Team-red)]()
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Lab Overview

This repository implements a complete information security lab covering four practical areas:

| Lab | Topic | Key Tools |
|-----|-------|-----------|
| [Lab 1](#lab-1--siem--splunk-analysis) | SIEM & Splunk Log Analysis | Splunk, SPL, BOTSv1 dataset |
| [Lab 2](#lab-2--symmetric-cryptography) | Symmetric Cryptography | OpenSSL, AES, DES, sslscan, sslyze |
| [Lab 3](#lab-3--rsa--diffie-hellman--mitm) | RSA, Diffie-Hellman & MITM Attack | OpenSSL, Python |
| [Lab 4](#lab-4--hashing-password-cracking--storage-encryption) | Hashing, Password Cracking & Encryption | John the Ripper, Hashcat, VeraCrypt |
| [Assignment](#assignment--adversary-emulation--detection-lab) | Adversary Emulation & Detection | Atomic Red Team, Sysmon, Splunk, MITRE ATT&CK |

---

## Lab Environment

```
┌──────────────────────────────────────────────────────────────┐
│                   Virtual Lab Network (NAT)                  │
│                                                              │
│  ┌─────────────────────────┐   ┌──────────────────────────┐  │
│  │   Kali Linux / Ubuntu   │   │   Windows Server 2019    │  │
│  │   2 vCPU | 4 GB RAM     │   │   2 vCPU | 4 GB RAM      │  │
│  │                         │   │                          │  │
│  │  • Splunk Enterprise    │◄──│  • Sysmon                │  │
│  │    (Receiver :9997)     │   │  • Splunk Universal      │  │
│  │  • OpenSSL              │   │    Forwarder             │  │
│  │  • John the Ripper      │   │  • Atomic Red Team       │  │
│  │  • Hashcat              │   │  • OpenSSL               │  │
│  │  • VeraCrypt            │   │                          │  │
│  └─────────────────────────┘   └──────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘
```

### Setup Guides

| Step | Guide |
|------|-------|
| 1 | [Install VMware Workstation Pro](setup/docs/01-install-vmware.md) |
| 2 | [Install Kali Linux VM](setup/docs/02-install-kali-vm.md) |
| 3 | [Install Ubuntu Server](setup/docs/03-install-ubuntu-server.md) |
| 4 | [Configure Ubuntu Server](setup/docs/04-configure-ubuntu-server.md) |
| 5 | [Install Splunk on Linux](setup/docs/05-splunk-linux.md) |
| 6 | [Install Splunk on Windows](setup/docs/06-splunk-windows.md) |

---

## Lab 1 — SIEM & Splunk Analysis

**Objective:** Understand how a Security Operations Center (SOC) uses Splunk to detect real attacks using the Boss of the SOC v1 (BOTSv1) dataset.

### What is SIEM?

A **Security Information and Event Management (SIEM)** system is the central nervous system of a SOC. It collects logs from every device on the network — firewalls, servers, endpoints — indexes them in real-time, and fires alerts when it detects attack patterns.

**Splunk** is the industry-leading SIEM platform. It uses **SPL (Search Processing Language)** to query billions of events in seconds.

### Quick Start

```bash
# Start Splunk (Linux)
cd /opt/splunk/bin
sudo ./splunk start

# Access Splunk UI
# http://localhost:8000
```

### SPL Query Cheat Sheet

```splunk
# 1. Basic search with source type filter
index=botsv1 sourcetype="stream:http"

# 2. Table view with selected fields
index=botsv1 sourcetype="stream:http" | table _time c_ip dest_ip uri status

# 3. Aggregation — count by field
| stats count by src_ip

# 4. Boolean filter — multiple status codes
index=botsv1 sourcetype="stream:http" (status=404 OR status=500) AND http_method=GET
```

### Detection Use Cases

→ Full queries: [`lab1-siem-splunk/splunk-queries/`](lab1-siem-splunk/splunk-queries/)

| Use Case | SPL File |
|----------|---------|
| Brute Force Detection (Event 4625) | [brute_force.spl](lab1-siem-splunk/splunk-queries/brute_force.spl) |
| Suspicious DNS Lookups | [suspicious_dns.spl](lab1-siem-splunk/splunk-queries/suspicious_dns.spl) |
| Web Reconnaissance (Joomla) | [web_recon.spl](lab1-siem-splunk/splunk-queries/web_recon.spl) |
| SQL Injection Detection | [sql_injection.spl](lab1-siem-splunk/splunk-queries/sql_injection.spl) |
| Web Shell / Backdoor | [webshell.spl](lab1-siem-splunk/splunk-queries/webshell.spl) |
| Suspicious User Agents | [user_agents.spl](lab1-siem-splunk/splunk-queries/user_agents.spl) |
| Data Exfiltration (Volume) | [data_exfil.spl](lab1-siem-splunk/splunk-queries/data_exfil.spl) |

→ Full theory: [`lab1-siem-splunk/docs/siem-theory.md`](lab1-siem-splunk/docs/siem-theory.md)

---

## Lab 2 — Symmetric Cryptography

**Objective:** Understand symmetric encryption algorithms (DES, 3DES, AES), cipher modes (ECB vs CBC), and use TLS scanning tools to audit real-world servers.

### Key Concepts

- **AES-256** — current gold standard; 256-bit key, 128-bit block
- **DES** — legacy, 56-bit key, broken; do not use in production
- **ECB mode** — deterministic, leaks patterns; **never use for images or repeated data**
- **CBC mode** — uses IV for randomness; much more secure

### Quick Commands

```bash
# Encrypt a file with AES-256-CBC
openssl enc -aes-256-cbc -in message.txt -out encrypted.bin -k mypassword -pbkdf2

# Decrypt
openssl enc -d -aes-256-cbc -in encrypted.bin -out decrypted.txt -k mypassword -pbkdf2

# Time comparison — DES vs AES-128 vs AES-256
time openssl enc -des-cbc     -in message.txt -out out_des.bin     -k pass -pbkdf2 -provider legacy
time openssl enc -aes-128-cbc -in message.txt -out out_aes128.bin  -k pass -pbkdf2
time openssl enc -aes-256-cbc -in message.txt -out out_aes256.bin  -k pass -pbkdf2

# TLS audit with sslscan
sslscan badssl.com:443
sslscan badssl.com:443 | grep -iE "TLSv1\.0|TLSv1\.1|RC4|3DES|NULL"
```

→ All scripts: [`lab2-symmetric-crypto/scripts/`](lab2-symmetric-crypto/scripts/)  
→ Full guide: [`lab2-symmetric-crypto/docs/symmetric-crypto.md`](lab2-symmetric-crypto/docs/symmetric-crypto.md)

---

## Lab 3 — RSA, Diffie-Hellman & MITM

**Objective:** Implement RSA hybrid encryption, Diffie-Hellman key exchange, and simulate a Man-in-the-Middle attack.

### Key Concepts

- **RSA** — asymmetric; max data ≈ key size (2048-bit key → ~245 bytes); slow for bulk data
- **Hybrid Encryption** — RSA encrypts the AES key; AES encrypts the data (digital envelope)
- **Diffie-Hellman** — two parties derive a shared secret over a public channel without transmitting it
- **MITM** — attacker intercepts DH exchange and impersonates both parties

### Quick Commands

```bash
# Generate RSA key pair (2048-bit)
openssl genpkey -algorithm RSA -out rsa_private.pem -pkeyopt rsa_keygen_bits:2048
openssl rsa -pubout -in rsa_private.pem -out rsa_public.pem

# Generate AES key (32 bytes = AES-256)
openssl rand -out aes_key.bin 32

# Hybrid: encrypt AES key with RSA, then encrypt data with AES
openssl pkeyutl -encrypt -pubin -inkey rsa_public.pem -in aes_key.bin -out aes_key.enc
openssl enc -aes-256-cbc -in large_file.bin -out encrypted.bin -pass file:./aes_key.bin

# DH key exchange simulation
python3 lab3-rsa-diffie-hellman/scripts/dh_key_exchange.py

# MITM simulation
python3 lab3-rsa-diffie-hellman/scripts/mitm_simulation.py
```

→ All scripts: [`lab3-rsa-diffie-hellman/scripts/`](lab3-rsa-diffie-hellman/scripts/)  
→ Full guide: [`lab3-rsa-diffie-hellman/docs/rsa-dh-mitm.md`](lab3-rsa-diffie-hellman/docs/rsa-dh-mitm.md)

---

## Lab 4 — Hashing, Password Cracking & Storage Encryption

**Objective:** Generate and verify hashes, perform controlled password cracking, and implement VeraCrypt storage encryption.

### Key Concepts

- **Hashing** — one-way function; any input → fixed-length digest; irreversible
- **Salting** — random value prepended to password before hashing; defeats rainbow tables
- **John the Ripper** — dictionary and brute-force password cracker
- **Hashcat** — GPU-accelerated hash cracker; supports 300+ hash types

### Quick Commands

```bash
# Generate hashes
openssl dgst -md5    file.txt
openssl dgst -sha256 file.txt
openssl dgst -sha512 file.txt

# Linux password hash (salted)
openssl passwd -salt SALT mypassword > salted-hash.txt

# Crack with John the Ripper
john hash.txt --wordlist=/usr/share/wordlists/rockyou.txt

# Identify hash type
hashid "5f4dcc3b5aa765d61d8327deb882cf99"

# Crack with Hashcat
hashcat -a 0 -m 0 "5f4dcc3b5aa765d61d8327deb882cf99" /usr/share/wordlists/rockyou.txt

# SSH brute force simulation (Hydra)
hydra -l kali -P password.txt 127.0.0.1 ssh
```

→ All scripts: [`lab4-hashing-password/scripts/`](lab4-hashing-password/scripts/)  
→ Full guide: [`lab4-hashing-password/docs/hashing-cracking.md`](lab4-hashing-password/docs/hashing-cracking.md)

---

## Assignment — Adversary Emulation & Detection Lab

**Objective:** Simulate real MITRE ATT&CK techniques using Atomic Red Team on Windows Server, then detect every attack using Splunk queries on Sysmon logs.

### Attack → Detection Matrix

| # | ATT&CK ID | Technique | Tactic | Sysmon Event | SPL Query |
|---|-----------|-----------|--------|-------------|-----------|
| 1 | T1053.005 | Scheduled Task (Persistence) | Persistence | Event ID 1 | [t1053_scheduled_task.spl](assignment-adversary-emulation/splunk-queries/t1053_scheduled_task.spl) |
| 2 | T1218.005 | MSHTA Defense Evasion | Defense Evasion | Event ID 1 | [t1218_mshta.spl](assignment-adversary-emulation/splunk-queries/t1218_mshta.spl) |
| 3 | T1003.001 | LSASS Memory Dump | Credential Access | Event ID 10 | [t1003_lsass_dump.spl](assignment-adversary-emulation/splunk-queries/t1003_lsass_dump.spl) |
| 4 | T1059.001 | PowerShell Download | Execution | Event ID 1 | [t1059_powershell.spl](assignment-adversary-emulation/splunk-queries/t1059_powershell.spl) |
| 5 | T1112 | Registry Modification | Defense Evasion | Event ID 13 | [t1112_registry.spl](assignment-adversary-emulation/splunk-queries/t1112_registry.spl) |

### Run the Attacks (PowerShell on Windows Server)

```powershell
# Install Atomic Red Team
Install-Module -Name invoke-atomicredteam,powershell-yaml -Scope CurrentUser -Force

# Run each attack
Invoke-AtomicTest T1053.005  # Scheduled Task
Invoke-AtomicTest T1218.005  # MSHTA
Invoke-AtomicTest T1003.001  # LSASS Dump
Invoke-AtomicTest T1059.001  # PowerShell Download
Invoke-AtomicTest T1112       # Registry Modification
```

→ Full setup: [`assignment-adversary-emulation/docs/setup-guide.md`](assignment-adversary-emulation/docs/setup-guide.md)  
→ All SPL queries: [`assignment-adversary-emulation/splunk-queries/`](assignment-adversary-emulation/splunk-queries/)

---

## Repository Structure

```
infosec-lab/
├── README.md
├── LICENSE
├── .gitignore
│
├── setup/
│   └── docs/
│       ├── 01-install-vmware.md
│       ├── 02-install-kali-vm.md
│       ├── 03-install-ubuntu-server.md
│       ├── 04-configure-ubuntu-server.md
│       ├── 05-splunk-linux.md
│       └── 06-splunk-windows.md
│
├── lab1-siem-splunk/
│   ├── splunk-queries/              ← SPL detection queries
│   └── docs/siem-theory.md
│
├── lab2-symmetric-crypto/
│   ├── scripts/                     ← OpenSSL automation scripts
│   └── docs/symmetric-crypto.md
│
├── lab3-rsa-diffie-hellman/
│   ├── scripts/                     ← Python DH and MITM simulations
│   └── docs/rsa-dh-mitm.md
│
├── lab4-hashing-password/
│   ├── scripts/                     ← Hashing, cracking, brute force scripts
│   └── docs/hashing-cracking.md
│
├── assignment-adversary-emulation/
│   ├── attack-scripts/              ← ART PowerShell wrappers
│   ├── splunk-queries/              ← Detection SPL for each ATT&CK technique
│   └── docs/
│       ├── setup-guide.md
│       └── mitre-mapping.md
│
├── scripts/
│   └── setup_lab.sh                 ← One-command lab bootstrap
│
└── docs/
    ├── architecture.md
    └── references.md
```

---

## MITRE ATT&CK Coverage

```
Initial Access      ░░░░░░░░░░
Execution           ██████████  T1059.001 (PowerShell)
Persistence         ██████████  T1053.005 (Scheduled Task)
Defense Evasion     ██████████  T1218.005 (MSHTA), T1112 (Registry)
Credential Access   ██████████  T1003.001 (LSASS Dump)
Discovery           ░░░░░░░░░░
Lateral Movement    ░░░░░░░░░░
```

---

## References

- [Splunk BOTSv1 Dataset](https://github.com/splunk/botsv1)
- [Atomic Red Team](https://www.atomicredteam.io/)
- [MITRE ATT&CK Framework](https://attack.mitre.org/)
- [Sysmon Configuration](https://github.com/SwiftOnSecurity/sysmon-config)
- [badssl.com — TLS Testing](https://badssl.com)
- [SecList Wordlists](https://github.com/danielmiessler/SecLists)
- [Reference SOC Lab](https://github.com/gavinpaultech/SOC-Lab)

---

> ⚠️ **Disclaimer:** All attack simulations are conducted in isolated virtual lab environments for educational purposes only.
