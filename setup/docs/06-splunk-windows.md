# 06 — Splunk Installation (Windows Server)

## 1. Download Installers

Go to https://www.splunk.com/en_us/download.html and download:
- **Splunk Enterprise** (full installer for Windows)
- **Splunk Universal Forwarder** (for forwarding logs to the Linux Splunk server)

> You need a free Splunk account to download.

## 2. Install Splunk Enterprise (Windows)

```
1. Run the Splunk Enterprise .msi installer.
2. Accept the licence agreement.
3. Choose installation directory (default: C:\Program Files\Splunk).
4. Set admin username and password.
5. Click Install → Finish.
6. Splunk starts automatically and opens the browser at http://localhost:8000.
```

## 3. Install Splunk Universal Forwarder (Windows)

This is installed on Windows Server to forward Sysmon logs to the Splunk server on Linux.

```
1. Run the Universal Forwarder .msi installer.
2. Check "View License Agreement".
3. Click "Customize Options" to verify the installation path.
4. Set the Deployment Server (leave blank for now) → Next.
5. Set the Receiving Indexer:
   - Hostname: <Linux Splunk server IP>  (e.g., 192.168.66.3)
   - Port:     9997
6. Click Install → Finish.
```

## 4. Configure the Universal Forwarder to Monitor Sysmon Logs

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

## 5. Verify Logs Arriving in Splunk (Linux)

In the Splunk UI on Linux:

```splunk
index=main sourcetype="XmlWinEventLog:Microsoft-Windows-Sysmon/Operational"
| head 10
```

If events appear, the forwarding pipeline is working correctly.
