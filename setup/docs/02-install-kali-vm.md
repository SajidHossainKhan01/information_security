# 02 — Installing Kali Linux VM

## Pre-requisite

Download the **pre-built Kali Linux VMware image** from the official Kali site:  
**https://www.kali.org/get-kali/#kali-platforms**

Select the VMware image (`.7z` or `.zip`), download, and extract it.

## Import into VMware

```
1. Open VMware Workstation Pro.
2. Click File → Open.
3. Browse to the extracted Kali folder and select the .vmx configuration file → Open.
4. The Kali VM now appears in the VMware library.
5. Click "Power on this virtual machine".
6. Wait for the boot sequence to complete.
```

## Login

```
Username: kali
Password: kali
```

## Post-Login Check

```bash
# Verify network connectivity
ip address
ping -c 3 google.com

# Update the system
sudo apt update && sudo apt upgrade -y
```
