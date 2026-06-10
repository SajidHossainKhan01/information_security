#!/usr/bin/env bash
# =============================================================================
# ecb_vs_cbc_demo.sh
# Lab 2: ECB vs CBC Mode — Visual Pattern Leakage Demonstration
# Requires: sample.jpg in current directory (or ImageMagick to auto-create)
# Usage: bash ecb_vs_cbc_demo.sh
# =============================================================================
set -euo pipefail

echo "========================================"
echo "  Lab 2: ECB vs CBC Pattern Leakage Demo"
echo "========================================"
echo ""

if [[ ! -f sample.jpg ]]; then
    echo "[!] sample.jpg not found."
    if command -v convert >/dev/null 2>&1; then
        echo "[*] Creating synthetic gradient image with ImageMagick..."
        convert -size 256x256 gradient:white-black sample.jpg
    else
        echo "[!] ImageMagick not available. Please provide a sample.jpg."
        exit 1
    fi
fi

# Generate key and IV
openssl rand -hex 32 > aes256.key
openssl rand -hex 16 > aes_iv.hex
echo "[*] AES-256 key : $(cat aes256.key)"
echo "[*] IV          : $(cat aes_iv.hex)"

echo ""
echo "--- Encrypting with ECB (INSECURE) ---"
openssl enc -aes-256-ecb \
    -in sample.jpg \
    -out sample_ecb.enc \
    -K "$(cat aes256.key)" \
    -nosalt
echo "    Output: sample_ecb.enc ($(wc -c < sample_ecb.enc) bytes)"

echo ""
echo "--- Encrypting with CBC (SECURE) ---"
openssl enc -aes-256-cbc \
    -in sample.jpg \
    -out sample_cbc.enc \
    -K "$(cat aes256.key)" \
    -iv "$(cat aes_iv.hex)" \
    -nosalt
echo "    Output: sample_cbc.enc ($(wc -c < sample_cbc.enc) bytes)"

echo ""
echo "--- Block Repetition Analysis (higher count = more pattern leakage) ---"
echo ""
echo "ECB — top 5 most repeated 32-byte blocks:"
xxd -p sample_ecb.enc | tr -d '\n' | fold -w32 | sort | uniq -c | sort -nr | head -5

echo ""
echo "CBC — top 5 most repeated 32-byte blocks:"
xxd -p sample_cbc.enc | tr -d '\n' | fold -w32 | sort | uniq -c | sort -nr | head -5

rm -f aes256.key aes_iv.hex sample_ecb.enc sample_cbc.enc

echo ""
echo "Conclusion: ECB shows repeating blocks — the original image structure"
echo "is visible in the ciphertext. CBC produces random-looking output."
