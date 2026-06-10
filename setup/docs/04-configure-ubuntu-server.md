# 04 — Configuring Ubuntu Server

## 1. Check Current IP

```bash
ip address
```

## 2. Set a Static IP Address

Edit the Netplan configuration:

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

Replace the contents with:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    ens33:
      addresses:
        - 192.168.66.3/24
      nameservers:
        addresses: [8.8.8.8]
      routes:
        - to: default
          via: 192.168.66.2
    ens37:
      dhcp4: false
```

> Note: Replace `ens33` / `ens37` with your actual interface names (check `ip address`).  
> Replace `192.168.66.2` with your VMware NAT gateway (check VMware → Edit → Virtual Network Editor).

## 3. Make the Configuration Persistent

```bash
sudo nano /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
```

Add:

```
network: {config: disable}
```

## 4. Apply Changes

```bash
sudo netplan apply
ip address    # verify new static IP
ping google.com -c 3
```

## 5. SSH Access with Solar-PuTTY

Download free SSH client:  
https://www.solarwinds.com/free-tools/solar-putty

```
1. Extract and run Solar-PuTTY.
2. Click "New Session".
3. Enter:
   - Hostname: 192.168.66.3
   - Username: <your username>
   - Password: <your password>
4. Save the session.
5. Click the session tab to connect.
6. Click Accept on the host key prompt.
```

## 6. Update & Install Essentials

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl wget net-tools git
```
