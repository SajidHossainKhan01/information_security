# Lab 2 — Symmetric Cryptography

## Objectives

- Understand symmetric encryption and its applications
- Compare DES, 3DES, and AES in terms of security and performance
- Understand the impact of key size, cipher mode (ECB vs CBC), and padding
- Use `sslscan` and `sslyze` to audit real-world TLS configurations

## Tools Required

- Kali Linux with OpenSSL, sslscan, sslyze
- Text editor
- Sample text file and sample image

---

## Theory

### Symmetric Encryption

Symmetric encryption uses the **same key** for both encryption and decryption. Both parties must securely share this secret key. If an attacker obtains it, all encrypted communication is compromised.

### Block vs Stream Ciphers

| Type | How it works | Examples |
|------|-------------|---------|
| **Block cipher** | Divides plaintext into fixed-size blocks (e.g., 128 bits) and encrypts each | AES, DES, 3DES |
| **Stream cipher** | Generates a continuous keystream, combines with plaintext one bit/byte at a time | RC4, ChaCha20 |

### Cipher Modes of Operation

| Mode | Full Name | Security | Notes |
|------|-----------|---------|-------|
| **ECB** | Electronic Codebook | ❌ Insecure | Same plaintext → same ciphertext; leaks patterns |
| **CBC** | Cipher Block Chaining | ✅ Secure | XOR with previous block; needs IV |
| **CTR** | Counter | ✅ Secure | Turns block cipher into stream cipher |
| **GCM** | Galois/Counter Mode | ✅✅ Best | Provides encryption + integrity (AEAD) |

### Algorithm Comparison

| Algorithm | Type | Key/Block Size | Status | Use |
|-----------|------|----------------|--------|-----|
| **AES** | Block | 128/192/256-bit key, 128-bit block | ✅ Current standard | TLS, disk encryption |
| **DES** | Block | 56-bit key, 64-bit block | ❌ Broken (1999) | Legacy only |
| **3DES** | Block | 112/168-bit key, 64-bit block | ⚠️ Deprecated | Being phased out |

---

## Activities

### Activity 1: Basic AES Encryption & Decryption

```bash
# Create a test message
echo "This is my confidential message." > message.txt

# Encrypt with AES-256-CBC
openssl enc -aes-256-cbc -in message.txt -out message_enc.bin -k mypassword -pbkdf2

# Decrypt
openssl enc -d -aes-256-cbc -in message_enc.bin -out message_dec.txt -k mypassword -pbkdf2

# Verify
cat message_dec.txt
```

### Activity 2: Performance Comparison — DES vs AES

```bash
# Time each cipher
time openssl enc -des-cbc -in message.txt -out out_des.bin \
  -k mypassword -pbkdf2 -provider legacy

time openssl enc -aes-128-cbc -in message.txt -out out_aes128.bin \
  -k mypassword -pbkdf2

time openssl enc -aes-256-cbc -in message.txt -out out_aes256.bin \
  -k mypassword -pbkdf2

# Compare output sizes
ls -l out_des.bin out_aes128.bin out_aes256.bin
stat out_des.bin; stat out_aes128.bin; stat out_aes256.bin
```

**Expected observation:** AES-256 is comparable in speed to AES-128 (hardware-accelerated on modern CPUs) and far more secure than DES.

### Activity 3: ECB vs CBC — Visual Pattern Leakage

```bash
# Generate a random 256-bit key and 128-bit IV
openssl rand -hex 32 > aes256.key
openssl rand -hex 16 > aes_iv.hex

# Encrypt an image with ECB mode (INSECURE — patterns visible)
openssl enc -aes-256-ecb \
  -in sample.jpg -out sample_ecb.enc \
  -K $(cat aes256.key) -nosalt

# Encrypt the same image with CBC mode (SECURE — random-looking output)
openssl enc -aes-256-cbc \
  -in sample.jpg -out sample_cbc.enc \
  -K $(cat aes256.key) \
  -iv $(cat aes_iv.hex) -nosalt

# Compare block repetition (ECB will show repeated hex blocks)
echo "--- ECB repeating blocks ---"
xxd -p sample_ecb.enc | tr -d '\n' | fold -w32 | sort | uniq -c | sort -nr | head -5

echo "--- CBC (no repeating blocks expected) ---"
xxd -p sample_cbc.enc | tr -d '\n' | fold -w32 | sort | uniq -c | sort -nr | head -5
```

> **Why ECB is insecure:** Identical plaintext blocks always produce identical ciphertext blocks. For images (which have large uniform regions), ECB reveals the structure of the original image in the encrypted output.

### Activity 4: TLS Audit with sslscan

```bash
# Full scan of a target
sslscan badssl.com:443

# Scan specific vulnerable endpoints on badssl.com
sslscan rc4.badssl.com:443
sslscan tls-v1-0.badssl.com:443

# Extract only deprecated protocols
sslscan badssl.com:443 | grep -iE "TLSv1\.0|TLSv1\.1|SSLv3|SSLv2"

# Extract weak ciphers
sslscan badssl.com:443 | grep -iE "RC4|3DES|DES|EXPORT|NULL|LOW|WEAK|MD5"

# Check for vulnerabilities
sslscan badssl.com:443 | grep -iE "Heartbleed|POODLE|FREAK|DROWN|Logjam"

# Check certificate details
sslscan badssl.com:443 | grep -E "Subject:|Issuer:|Not After|Not Before"

# STARTTLS checks for mail servers
sslscan --starttls=smtp smtp.gmail.com:587
sslscan --starttls=imap imap.gmail.com:143
```

### Activity 5: TLS Audit with sslyze

```bash
# Quick triage
sslyze badssl.com:443

# Deep certificate inspection
sslyze --certinfo badssl.com:443

# Check compression (CRIME attack surface), renegotiation, HTTP/2
sslyze --compression --reneg --http2 badssl.com:443

# STARTTLS for SMTP
sslyze --starttls=smtp smtp.google.com:25

# Save JSON output for automation/CI pipelines
sslyze badssl.com:443 --json_out=badssl_report.json
```

---

## Expected Results

| Test | Expected Outcome |
|------|-----------------|
| AES-256-CBC encrypt/decrypt | Original message recovered exactly |
| DES vs AES-256 performance | AES-256 faster; DES slower and insecure |
| ECB encrypted image | Visual patterns of original image visible in ciphertext |
| CBC encrypted image | Random-looking noise; no pattern leakage |
| sslscan badssl.com | Reports deprecated TLS versions and weak ciphers |
| sslscan badssl.com TLSv1.0 | "TLSv1.0 enabled" warning shown |

---

## Key Takeaways

1. **Never use ECB mode** for anything with repeating data (images, structured files)
2. **AES-256-GCM** is the recommended choice for modern applications
3. **TLS 1.0 and 1.1** should be disabled; only TLS 1.2+ should be accepted
4. **RC4, 3DES, and NULL ciphers** must be disabled in TLS configurations
5. **CBC padding oracle attacks** (POODLE) affect TLS 1.0; use GCM instead
