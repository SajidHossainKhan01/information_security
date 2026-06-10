# 05 — Splunk Installation (Linux / Ubuntu Server)

## 1. Download Splunk

```bash
wget -O splunk-10.0.2-e2d18b4767e9-linux-amd64.deb \
  "https://download.splunk.com/products/splunk/releases/10.0.2/linux/splunk-10.0.2-e2d18b4767e9-linux-amd64.deb"
```

## 2. Install

```bash
sudo dpkg -i splunk-10.0.2-e2d18b4767e9-linux-amd64.deb
```

## 3. Verify Installation Directory

```bash
cd /opt/splunk/
ls
```

## 4. Start Splunk & Set Admin Credentials

```bash
cd /opt/splunk/bin
sudo ./splunk start
# Accept the licence agreement: type 'y' and Enter
# Set an admin username and password when prompted
```

## 5. Enable Splunk to Start on Boot

```bash
sudo /opt/splunk/bin/splunk enable boot-start
```

## 6. Enable Receiving on Port 9997

This allows the Windows Universal Forwarder to send logs to this Splunk instance.

```bash
sudo /opt/splunk/bin/splunk enable listen 9997 -auth admin:<your_password>
```

Or via the UI:
```
Settings → Forwarding and Receiving → Configure Receiving → New Receiving Port → 9997
```

## 7. Access the Splunk UI

```
URL: http://<server_ip>:8000
Username: admin
Password: <password you set>
```

## 8. Load the BOTSv1 Dataset

```bash
# Copy the botsv1-attack-only.tgz to /opt/splunk/etc/apps/
sudo cp botsv1-attack-only.tgz /opt/splunk/etc/apps/
cd /opt/splunk/etc/apps/
sudo tar -xzf botsv1-attack-only.tgz
sudo /opt/splunk/bin/splunk restart
```

After restart, the `botsv1` index will be available for search.
