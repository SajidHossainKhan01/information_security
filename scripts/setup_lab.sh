#!/usr/bin/env bash
# =============================================================================
# setup_lab.sh — InfoSec Lab Bootstrap (Linux / Kali)
# Installs all tools required for Labs 1–4 and the Assignment.
#
# Usage: sudo bash scripts/setup_lab.sh
# Tested on: Kali Linux 2024.x / Ubuntu 22.04
# =============================================================================
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
section() { echo -e "\n${CYAN}━━━ $* ━━━${NC}\n"; }

[[ "$EUID" -eq 0 ]] || { echo "Run as root: sudo bash scripts/setup_lab.sh"; exit 1; }

echo ""
echo "============================================================"
echo "  InfoSec Lab — Tool Installation Bootstrap"
echo "============================================================"
echo ""

# ── System update ─────────────────────────────────────────────────────────────
section "System Update"
apt-get update -qq
info "Package lists updated."

# ── Lab 1: SIEM tools ─────────────────────────────────────────────────────────
section "Lab 1 — SIEM / Splunk dependencies"
apt-get install -y -qq curl wget net-tools
info "curl, wget, net-tools installed."

# ── Lab 2: Symmetric cryptography ─────────────────────────────────────────────
section "Lab 2 — Symmetric Cryptography"
apt-get install -y -qq openssl sslscan imagemagick
info "openssl, sslscan, imagemagick installed."

if command -v pip3 >/dev/null 2>&1; then
    pip3 install sslyze --quiet
    info "sslyze installed."
else
    warn "pip3 not found — install Python 3 then: pip3 install sslyze"
fi

# ── Lab 3: Asymmetric cryptography ────────────────────────────────────────────
section "Lab 3 — RSA & Diffie-Hellman"
apt-get install -y -qq openssl python3
info "openssl, python3 available."

# ── Lab 4: Hashing & password cracking ───────────────────────────────────────
section "Lab 4 — Hashing & Password Cracking"
apt-get install -y -qq john hashcat hydra wordlists hashid

# Unzip rockyou if needed
if [[ -f /usr/share/wordlists/rockyou.txt.gz && ! -f /usr/share/wordlists/rockyou.txt ]]; then
    info "Unzipping rockyou.txt ..."
    gunzip /usr/share/wordlists/rockyou.txt.gz
fi

info "john, hashcat, hydra, wordlists, hashid installed."

# VeraCrypt
if ! command -v veracrypt >/dev/null 2>&1; then
    warn "VeraCrypt not installed via apt."
    info "Download manually from https://veracrypt.fr/en/Downloads.html"
    info "Install: sudo apt install ./veracrypt-*-setup-gui-x64.deb"
else
    info "VeraCrypt already installed."
fi

# ── Assignment: Splunk receiver setup ─────────────────────────────────────────
section "Assignment — Splunk Receiver Port"
if [[ -f /opt/splunk/bin/splunk ]]; then
    info "Enabling Splunk receiver on port 9997 ..."
    /opt/splunk/bin/splunk enable listen 9997 -auth admin:admin 2>/dev/null || \
        warn "Could not enable listener — Splunk may not be started or credentials differ."
else
    warn "Splunk not found at /opt/splunk — install it first (see setup/docs/05-splunk-linux.md)"
fi

# ── Make all scripts executable ───────────────────────────────────────────────
section "Setting script permissions"
find /home/claude/infosec-lab -name "*.sh" -exec chmod +x {} \;
find /home/claude/infosec-lab -name "*.py" -exec chmod +x {} \;
info "All scripts marked executable."

# ── Summary ───────────────────────────────────────────────────────────────────
section "Installation Summary"

tools=(openssl sslscan john hashcat hydra python3)
for t in "${tools[@]}"; do
    if command -v "$t" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✔${NC}  $t"
    else
        echo -e "  ${RED}✘${NC}  $t  (not found)"
    fi
done

echo ""
info "Bootstrap complete."
echo ""
echo "  Next steps:"
echo "  1. Install Splunk:  see setup/docs/05-splunk-linux.md"
echo "  2. Load BOTSv1:     see lab1-siem-splunk/docs/siem-theory.md"
echo "  3. Run Lab 2:       bash lab2-symmetric-crypto/scripts/aes_encrypt_decrypt.sh"
echo "  4. Run Lab 3:       python3 lab3-rsa-diffie-hellman/scripts/dh_key_exchange.py"
echo "  5. Run Lab 4:       bash lab4-hashing-password/scripts/hash_demo.sh"
echo ""
