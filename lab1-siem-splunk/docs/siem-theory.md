# Lab 1 — SIEM & Splunk: Theory Guide

## What is SIEM?

**Security Information and Event Management (SIEM)** is the central nervous system of a Security Operations Center (SOC). In a typical enterprise network, every device — firewalls, servers, routers, antivirus — generates thousands of log entries per minute. No human team can monitor all of these individually.

A SIEM solves this by:
- Collecting all logs into one centralised platform
- Analysing events in real time
- Correlating events across multiple sources
- Alerting analysts when it detects suspicious patterns

---

## What is Splunk?

Splunk is the industry-leading SIEM and data analytics platform. It takes raw log data from your entire network and transforms it into a searchable, visualisable intelligence platform.

### How Splunk Works

| Stage | Description |
|-------|-------------|
| **Data Ingestion** | Collects raw data from servers, firewalls, apps, endpoints via Forwarders |
| **Indexing** | Cleans, parses, and labels incoming data — makes it searchable like a search engine |
| **Search & Analysis** | SPL queries search billions of events in seconds |
| **Visualisation** | Raw text becomes charts, graphs, and live dashboards |
| **Alerting** | "Tripwires" — if Splunk sees 50 failed logins in one minute, it fires an alert |
| **Apps & Add-ons** | Extend Splunk with extra features via Splunkbase |

---

## Splunk Components

| Component | Role |
|-----------|------|
| **Universal Forwarder (UF)** | Lightweight agent; collects and forwards raw data from endpoints |
| **Heavy Forwarder (HF)** | Can pre-process data before forwarding |
| **Indexer** | Stores and indexes all data; handles replication for HA |
| **Search Head** | The UI; runs SPL queries, builds dashboards, generates alerts |
| **Deployment Server** | Pushes configuration and apps to forwarders at scale |
| **Cluster Master** | Manages indexer clusters for data replication |
| **License Manager** | Monitors daily data ingestion volume against the licence limit |

---

## SPL (Search Processing Language)

SPL is Splunk's query language — purpose-built for log and event data.

### Query Structure

```
index=<data_source>  [filters]  [| command]  [| command]  ...
```

### Core SPL Elements

| Element | Purpose | Example |
|---------|---------|---------|
| **index=** | Specifies which data index to search | `index=botsv1` |
| **sourcetype=** | Filters by log format/source | `sourcetype="stream:http"` |
| **\|** (pipe) | Chains commands | `... | stats count by src_ip` |
| **stats** | Aggregation functions (count, sum, avg) | `| stats count by src_ip` |
| **table** | Select columns to display | `| table _time src_ip uri` |
| **sort** | Order results | `| sort -count` |
| **where** | Filter after transformation | `| where count > 50` |
| **search** | Text search within results | `| search "union"` |
| **head/tail** | Limit results | `| head 10` |

---

## BOTSv1 Dataset

The **Boss of the SOC v1 (BOTSv1)** dataset is a realistic, anonymised capture of a real APT attack campaign against a fictitious company (`imreallynotbatman.com`). It includes web attacks, credential brute force, malware downloads, and C2 traffic.

**Index name:** `botsv1`

**Key source types:**

| Sourcetype | Data |
|------------|------|
| `stream:http` | HTTP request/response logs |
| `stream:dns` | DNS query logs |
| `WinEventLog:Security` | Windows authentication events |
| `XmlWinEventLog:Sysmon` | Sysmon process/network telemetry |
| `suricata` | IDS alerts |

---

## References

- [Splunk Guide to Easy Log Analysis — SecurityBlue Team](https://www.securityblue.team/blog/posts/splunk-guide-to-easy-log-analysis)
- [BOTSv1 Dataset](https://github.com/splunk/botsv1)
- [Splunk SPL Documentation](https://docs.splunk.com/Documentation/Splunk/latest/SearchReference)
