#!/usr/bin/env bash
# =============================================================================
# rsa_hybrid_encryption.sh
# Lab 3: RSA Key Generation, Hybrid Encryption, and Performance Comparison
# Usage: bash rsa_hybrid_encryption.sh
# =============================================================================
set -euo pipefail

echo "========================================"
echo "  Lab 3: RSA & Hybrid Encryption"
echo "========================================"

echo ""
echo "[1] Generating RSA-2048 key pair ..."
openssl genpkey -algorithm RSA -out rsa_private.pem -pkeyopt rsa_keygen_bits:2048
openssl rsa -pubout -in rsa_private.pem -out rsa_public.pem
echo "    Private key : rsa_private.pem"
echo "    Public key  : rsa_public.pem"
openssl rsa -in rsa_private.pem -text -noout | grep "Private-Key:"

echo ""
echo "[2] Generating AES-256 symmetric key (32 bytes) ..."
openssl rand -out aes_key.bin 32
echo "    AES key     : aes_key.bin  ($(wc -c < aes_key.bin) bytes)"

echo ""
echo "[3] Attempting RSA encryption on a large file (expect error) ..."
dd if=/dev/urandom of=large_file.bin bs=1M count=10 2>/dev/null
echo "    large_file.bin : 10 MB"
echo "    Running: openssl pkeyutl -encrypt -pubin -inkey rsa_public.pem -in large_file.bin ..."
openssl pkeyutl -encrypt -pubin -inkey rsa_public.pem \
    -in large_file.bin -out encrypted_rsa.bin 2>&1 || \
    echo "    ❌ ERROR: RSA cannot encrypt data larger than ~245 bytes (key size limit)"

echo ""
echo "[4] Hybrid Encryption: AES encrypts large file, RSA encrypts AES key ..."
echo "    Step 1 — Encrypt large_file.bin with AES-256-CBC:"
time openssl enc -aes-256-cbc \
    -in large_file.bin \
    -out encrypted_aes.bin \
    -pass file:./aes_key.bin

echo ""
echo "    Step 2 — Encrypt AES key with RSA (the 'digital envelope'):"
openssl pkeyutl -encrypt -pubin \
    -inkey rsa_public.pem \
    -in aes_key.bin \
    -out aes_key_encrypted.bin
echo "    AES key (encrypted with RSA): aes_key_encrypted.bin ($(wc -c < aes_key_encrypted.bin) bytes)"

echo ""
echo "[5] Hybrid Decryption: RSA decrypts AES key, AES decrypts data ..."
openssl pkeyutl -decrypt \
    -inkey rsa_private.pem \
    -in aes_key_encrypted.bin \
    -out aes_key_recovered.bin
openssl enc -d -aes-256-cbc \
    -in encrypted_aes.bin \
    -out decrypted_file.bin \
    -pass file:./aes_key_recovered.bin

# Verify
if cmp -s large_file.bin decrypted_file.bin; then
    echo "    ✅ Decryption successful — files match perfectly."
else
    echo "    ❌ Decryption mismatch!"
fi

# Cleanup
rm -f rsa_private.pem rsa_public.pem aes_key.bin large_file.bin \
      encrypted_aes.bin aes_key_encrypted.bin aes_key_recovered.bin \
      decrypted_file.bin encrypted_rsa.bin

echo ""
echo "Conclusion: RSA alone cannot encrypt large data."
echo "Hybrid encryption (RSA wraps AES key; AES encrypts data) solves this."
