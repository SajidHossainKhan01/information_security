#!/usr/bin/env bash
# =============================================================================
# hash_demo.sh
# Lab 4: Hash Generation, Comparison, and Salting
# Usage: bash hash_demo.sh
# =============================================================================
set -euo pipefail

echo "========================================"
echo "  Lab 4: Hash Generation & Salting Demo"
echo "========================================"

# ── Activity 1: Basic hashing ─────────────────────────────────────────────────
echo ""
echo "[1] Generating hashes of the same input with different algorithms:"
echo ""

echo "InfoSec Lab 4 - Hash Test" > hashtest.txt
echo "  Input: '$(cat hashtest.txt)'"
echo ""

echo "  MD5    (128-bit / 32 hex chars):"
openssl dgst -md5    hashtest.txt | sed 's/^/    /'

echo "  SHA-1  (160-bit / 40 hex chars):"
openssl dgst -sha1   hashtest.txt | sed 's/^/    /'

echo "  SHA-256 (256-bit / 64 hex chars):"
openssl dgst -sha256 hashtest.txt | sed 's/^/    /'

echo "  SHA-512 (512-bit / 128 hex chars):"
openssl dgst -sha512 hashtest.txt | sed 's/^/    /'

# ── Activity 2: Avalanche effect ─────────────────────────────────────────────
echo ""
echo "[2] Avalanche Effect — change 1 character, observe hash change:"
echo ""

echo "InfoSec Lab 4 - Hash Test" > original.txt
echo "InfoSec Lab 4 - Hash Xest" > modified.txt  # one char changed: T → X

HASH_A=$(sha256sum original.txt | awk '{print $1}')
HASH_B=$(sha256sum modified.txt | awk '{print $1}')

echo "  Original  : $HASH_A"
echo "  Modified  : $HASH_B"

# Count differing hex chars
DIFF=$(paste <(echo "$HASH_A" | fold -w1) <(echo "$HASH_B" | fold -w1) | \
       awk '$1 != $2 {count++} END {print count+0}')
echo ""
echo "  Hex chars changed: $DIFF / 64  (~$(( DIFF * 100 / 64 ))% of hash flipped)"

# ── Activity 3: Salted password hashing ──────────────────────────────────────
echo ""
echo "[3] Salted Password Hashing:"
echo ""
echo "  Unsalted MD5 of 'password123' (same every time — INSECURE):"
echo -n "password123" | md5sum | sed 's/^/    /'

echo ""
echo "  Salted SHA-512 hashes of 'password123' (different every time — SECURE):"
openssl passwd -6 "password123" | sed 's/^/    Hash 1: /'
openssl passwd -6 "password123" | sed 's/^/    Hash 2: /'
openssl passwd -6 "password123" | sed 's/^/    Hash 3: /'
echo "  → Three different hashes for the same password (different random salt each time)"

# Cleanup
rm -f hashtest.txt original.txt modified.txt
echo ""
echo "Done."
