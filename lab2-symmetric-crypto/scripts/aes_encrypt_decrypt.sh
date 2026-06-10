#!/usr/bin/env bash
# =============================================================================
# aes_encrypt_decrypt.sh
# Lab 2: AES Encryption and Decryption with OpenSSL
# InfoSec Lab — Symmetric Cryptography
# Usage: bash aes_encrypt_decrypt.sh
# =============================================================================
set -euo pipefail

echo "========================================"
echo "  Lab 2: AES Encryption/Decryption Demo"
echo "========================================"

echo ""
echo "[1] Creating test file..."
echo "This is my confidential message for AES-256-CBC encryption." > message.txt

echo "[2] Encrypting with AES-256-CBC (password-based) ..."
openssl enc -aes-256-cbc -in message.txt -out message_enc.bin -k mypassword -pbkdf2
echo "    Encrypted → message_enc.bin  ($(wc -c < message_enc.bin) bytes)"

echo ""
echo "[3] Decrypting ..."
openssl enc -d -aes-256-cbc -in message_enc.bin -out message_dec.txt -k mypassword -pbkdf2
echo "    Decrypted content: $(cat message_dec.txt)"

echo ""
echo "[4] Generating 1 MB random test file for performance comparison ..."
dd if=/dev/urandom of=test_1mb.bin bs=1M count=1 2>/dev/null

echo ""
echo "[5] Performance: DES-CBC vs AES-128-CBC vs AES-256-CBC"
echo "--- AES-128-CBC ---"
time openssl enc -aes-128-cbc -in test_1mb.bin -out /dev/null -k pass -pbkdf2

echo ""
echo "--- AES-256-CBC ---"
time openssl enc -aes-256-cbc -in test_1mb.bin -out /dev/null -k pass -pbkdf2

echo ""
echo "[6] Ciphertext size comparison ..."
openssl enc -aes-128-cbc -in message.txt -out out_aes128.bin -k pass -pbkdf2
openssl enc -aes-256-cbc -in message.txt -out out_aes256.bin -k pass -pbkdf2
ls -lh out_aes128.bin out_aes256.bin

# Cleanup
rm -f message.txt message_enc.bin message_dec.txt test_1mb.bin out_aes128.bin out_aes256.bin
echo ""
echo "Done."
