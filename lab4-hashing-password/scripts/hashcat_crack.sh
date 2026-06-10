#!/usr/bin/env bash
# =============================================================================
# hashcat_crack.sh
# Lab 4: Hash Identification and Cracking with Hashcat
# Usage: bash hashcat_crack.sh
# Requirements: hashcat, hashid, /usr/share/wordlists/rockyou.txt
# =============================================================================
set -euo pipefail

WORDLIST="/usr/share/wordlists/rockyou.txt"

echo "========================================"
echo "  Lab 4: Hashcat — Hash ID & Cracking"
echo "========================================"

command -v hashcat >/dev/null 2>&1 || { echo "ERROR: hashcat not installed. Run: sudo apt install hashcat"; exit 1; }

# ── Generate test hashes ──────────────────────────────────────────────────────
echo ""
echo "[1] Generating test hashes for known passwords ..."

PASS1="password"
PASS2="sunshine"
PASS3="dragon"

MD5_1=$(echo -n "$PASS1" | md5sum | awk '{print $1}')
MD5_2=$(echo -n "$PASS2" | md5sum | awk '{print $1}')
SHA1_3=$(echo -n "$PASS3" | sha1sum | awk '{print $1}')
SHA256_1=$(echo -n "$PASS1" | sha256sum | awk '{print $1}')

echo "  MD5('$PASS1')    = $MD5_1"
echo "  MD5('$PASS2')    = $MD5_2"
echo "  SHA-1('$PASS3')  = $SHA1_3"
echo "  SHA-256('$PASS1')= $SHA256_1"

# ── Identify hash types ───────────────────────────────────────────────────────
echo ""
echo "[2] Identifying hash types with hashid ..."
if command -v hashid >/dev/null 2>&1; then
    echo "  MD5 hash:"
    hashid "$MD5_1" | head -3 | sed 's/^/    /'
    echo "  SHA-256 hash:"
    hashid "$SHA256_1" | head -3 | sed 's/^/    /'
else
    echo "  hashid not installed (sudo apt install hashid)."
    echo "  MD5 format identified manually: 32 hex chars → -m 0"
    echo "  SHA-256 format: 64 hex chars → -m 1400"
fi

# ── Write hash files ──────────────────────────────────────────────────────────
echo "$MD5_1"  > md5_hashes.txt
echo "$MD5_2" >> md5_hashes.txt
echo "$SHA1_3" > sha1_hashes.txt
echo "$SHA256_1" > sha256_hashes.txt

# ── Crack MD5 hashes ──────────────────────────────────────────────────────────
echo ""
echo "[3] Cracking MD5 hashes with dictionary attack (-a 0 -m 0) ..."
hashcat -a 0 -m 0 md5_hashes.txt "$WORDLIST" \
    --quiet --status --status-timer=5 \
    --potfile-path=hashcat_results.pot 2>/dev/null || true

echo ""
echo "  Cracked MD5 results:"
hashcat -a 0 -m 0 md5_hashes.txt "$WORDLIST" \
    --show --potfile-path=hashcat_results.pot 2>/dev/null | sed 's/^/    /'

# ── Crack SHA-1 ───────────────────────────────────────────────────────────────
echo ""
echo "[4] Cracking SHA-1 hash (-a 0 -m 100) ..."
hashcat -a 0 -m 100 sha1_hashes.txt "$WORDLIST" \
    --quiet --potfile-path=hashcat_results.pot 2>/dev/null || true

echo "  Cracked SHA-1 results:"
hashcat -a 0 -m 100 sha1_hashes.txt "$WORDLIST" \
    --show --potfile-path=hashcat_results.pot 2>/dev/null | sed 's/^/    /'

# ── Brute-force 4-digit PIN ───────────────────────────────────────────────────
echo ""
echo "[5] Brute-force attack — cracking 4-digit PIN MD5 hash (-a 3 -m 0) ..."
PIN="2024"
PIN_HASH=$(echo -n "$PIN" | md5sum | awk '{print $1}')
echo "$PIN_HASH" > pin_hash.txt
echo "  PIN hash: $PIN_HASH  (plaintext: $PIN)"

hashcat -a 3 -m 0 pin_hash.txt "?d?d?d?d" \
    --quiet --potfile-path=hashcat_results.pot 2>/dev/null || true

echo "  Result:"
hashcat -a 3 -m 0 pin_hash.txt "?d?d?d?d" \
    --show --potfile-path=hashcat_results.pot 2>/dev/null | sed 's/^/    /'

# Cleanup
rm -f md5_hashes.txt sha1_hashes.txt sha256_hashes.txt pin_hash.txt hashcat_results.pot

echo ""
echo "Observation: MD5 and SHA-1 hashes of common passwords crack in milliseconds."
echo "Mitigation: Use bcrypt (cost factor ≥ 12) or Argon2id for password storage."
