# 03 — Installing Ubuntu Server

## Download ISO

**Ubuntu 22.04 LTS Server:**  
https://ubuntu.com/download/server#system-requirements-tab-lts

## Create the Virtual Machine

```
1. Click "Create a New Virtual Machine" in VMware.
2. Click Next on the wizard welcome screen.
3. Select "Installer disc image file (iso)" → Browse to the Ubuntu Server ISO → Open.
4. Give the VM a name (e.g., ubuntu-splunk-server).
5. Choose VM storage location → Click OK.
6. Keep default Processor Configuration (2 cores) → Next.
7. Allocate at least 4 GB RAM → Next.
8. Select NAT as the network type → Next.
9. Keep recommended I/O controller types → Next.
10. Keep recommended disk type → Next.
11. Select "Create a new virtual disk" → Next.
12. Set maximum disk size to 50 GB, select "Store as a single file" → Next.
13. Keep default disk file name → Next.
14. Click Finish — VM is created.
```

## Install Ubuntu Server

```
1. Power on the VM.
2. Select "Try or Install Ubuntu Server" → Enter.
3. Select English → Enter.
4. Select "Continue without updating" → Enter.
5. Keep default keyboard layout → Enter.
6. Select "Ubuntu Server" → Enter.
7. Wait for DHCP IP assignment → Enter.
8. Skip proxy (leave blank) → Enter.
9. Wait for mirror check → Enter.
10. Keep default storage configuration → Enter → Continue.
11. Enter server name, username, and password → Enter.
    (Remember these credentials!)
12. Select "Install OpenSSH server" → Enter.
13. Skip additional snaps → Enter.
14. Wait for installation to complete.
15. Select "Reboot Now" → Enter.
16. Login with your configured credentials.
```
