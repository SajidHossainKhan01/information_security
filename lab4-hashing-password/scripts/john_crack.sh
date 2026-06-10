#!/usr/bin/env bash
# =============================================================================
# john_crack.sh
# Lab 4: Password Cracking with John the Ripper
# Usage: bash john_crack.sh
# Requirements: john, /usr/share/wordlists/rockyou.txt (Kali default)
# =============================================================================
set -euo pipefail

WORDLIST="/usr/share/wordlists/rockyou.txt"
HASHES_FILE="john_hashes.txt"

echo "========================================"
echo "  Lab 4: John the Ripper — Cracking Demo"
echo "========================================"

# ── Check prerequisites ───────────────────────────────────────────────────────
command -v john >/dev/null 2>&1 || { echo "ERROR: john not installed. Run: sudo apt install john"; exit 1; }

if [[ ! -f "$WORDLIST" ]]; then
    echo "rockyou.txt not found. Trying to unzip..."
    if [[ -f /usr/share/wordlists/rockyou.txt.gz ]]; then
        sudo gunzip /usr/share/wordlists/rockyou.txt.gz
    else
        echo "ERROR: $WORDLIST not found."
        echo "On Kali: sudo apt install wordlists && sudo gunzip /usr/share/wordlists/rockyou.txt.gz"
        exit 1
    fi
fi

# ── Create a test hash file ───────────────────────────────────────────────────
echo ""
echo "[1] Creating test hash file (MD5crypt hashes of known passwords) ..."

# Generate salted MD5crypt hashes (Linux /etc/shadow style)
HASH_1=$(openssl passwd -1 -salt "aB3xY9" "password")
HASH_2=$(openssl passwd -1 -salt "kL7mN2" "iloveyou")
HASH_3=$(openssl passwd -1 -salt "pQ4rS8" "qwerty123")

cat > "$HASHES_FILE" << EOF
alice:${HASH_1}:1001:1001::/home/alice:/bin/bash
bob:${HASH_2}:1002:1002::/home/bob:/bin/bash
carol:${HASH_3}:1003:1003::/home/carol:/bin/bash
EOF

echo "  Hash file: $HASHES_FILE"
cat "$HASHES_FILE" | sed 's/^/    /'

# ── Identify hash format ──────────────────────────────────────────────────────
echo ""
echo "[2] John auto-detecting hash format ..."
john --list=formats | grep -i md5 | head -5 | sed 's/^/    /'

# ── Dictionary attack ─────────────────────────────────────────────────────────
echo ""
echo "[3] Dictionary attack using rockyou.txt ..."
john "$HASHES_FILE" --wordlist="$WORDLIST" --format=md5crypt 2>/dev/null || \
john "$HASHES_FILE" --wordlist="$WORDLIST" 2>/dev/null

# ── Show cracked passwords ────────────────────────────────────────────────────
echo ""
echo "[4] Cracked passwords:"
john "$HASHES_FILE" --show 2>/dev/null | sed 's/^/    /'

# ── Rules-based attack (mangling) ─────────────────────────────────────────────
echo ""
echo "[5] Rules-based attack (applies transformations: p@ssword, P4ssword, etc.) ..."
HARD_HASH=$(openssl passwd -1 -salt "xZ9wV3" "P@ssw0rd")
echo "harduser:${HARD_HASH}:1004:1004::/home/harduser:/bin/bash" >> "$HASHES_FILE"

john "$HASHES_FILE" --wordlist="$WORDLIST" --rules=Jumbo 2>/dev/null || \
john "$HASHES_FILE" --wordlist="$WORDLIST" --rules 2>/dev/null

echo ""
echo "[6] Final cracked results:"
john "$HASHES_FILE" --show 2>/dev/null | sed 's/^/    /'

# Cleanup
rm -f "$HASHES_FILE"
echo ""
echo "Key observation: Common passwords crack in seconds even when salted."
echo "Mitigation: Use bcrypt/Argon2 (designed to be slow) instead of MD5/SHA."
