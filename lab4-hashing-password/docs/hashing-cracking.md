# Lab 4 — Hashing, Password Cracking & Storage Encryption

## Objectives

- Understand cryptographic hash functions and their properties
- Generate and compare hashes (MD5, SHA-1, SHA-256, SHA-512)
- Understand salting and why it defeats rainbow table attacks
- Perform controlled password cracking with John the Ripper and Hashcat
- Simulate SSH brute force with Hydra
- Implement full-disk encryption with VeraCrypt

---

## Theory

### Cryptographic Hash Functions

A hash function takes an **arbitrary-length input** and produces a **fixed-length digest**. It is a one-way function — you cannot reverse a hash to recover the original input.

**Properties of a secure hash:**

| Property | Description |
|----------|-------------|
| **Deterministic** | Same input always → same output |
| **One-way (Pre-image resistant)** | Cannot compute input from output |
| **Avalanche effect** | Changing 1 bit of input changes ~50% of the output |
| **Collision resistant** | Infeasible to find two inputs with the same hash |
| **Fixed output size** | SHA-256 always outputs 256 bits regardless of input size |

**Common algorithms:**

| Algorithm | Output Size | Status |
|-----------|-------------|--------|
| MD5 | 128-bit (32 hex chars) | ❌ Broken — collisions found; do not use for security |
| SHA-1 | 160-bit (40 hex chars) | ❌ Deprecated — collision attack demonstrated (2017) |
| SHA-256 | 256-bit (64 hex chars) | ✅ Current standard |
| SHA-512 | 512-bit (128 hex chars) | ✅ High security |
| bcrypt | 60 chars | ✅ Best for passwords — slow by design |
| Argon2 | Variable | ✅ Winner of Password Hashing Competition (2015) |

---

### Password Salting

A **salt** is a random value added to a password *before* hashing. It is stored alongside the hash (in plaintext — the salt is not secret).

**Why salting is essential:**

| Attack | Without Salt | With Salt |
|--------|-------------|-----------|
| Rainbow table | ✅ Works — pre-computed hash lookup | ❌ Fails — must compute per-salt |
| Dictionary attack | Batch — one hash lookup per password | Per-user — must re-hash per salt |
| Credential stuffing | ✅ Reused hashes identified instantly | ❌ Different hash per site |

```
Without salt: hash("password123") = 482c811da5d5b4...  ← same for every user
With salt:    hash("sALt7xJ2" + "password123") = a3f82c...  ← unique per user
```

---

### John the Ripper

John the Ripper (JtR) is a password cracker that supports three main modes:

| Mode | Description |
|------|-------------|
| **Wordlist** | Tries every word in a dictionary file |
| **Rules** | Applies mangling rules to wordlist (e.g., `password` → `P@ssw0rd`) |
| **Incremental** | Brute-force — tries all character combinations |

---

### Hashcat

Hashcat is a GPU-accelerated hash cracker — typically 100× faster than CPU-based tools.

| Attack Mode | Flag | Description |
|-------------|------|-------------|
| Dictionary | `-a 0` | Wordlist attack |
| Combination | `-a 1` | Combines two wordlists |
| Brute-force | `-a 3` | Mask attack — defines charset/length |
| Rule-based | `-a 0 -r` | Dictionary + transformation rules |

**Hash type codes (-m):**

| Code | Hash Type |
|------|-----------|
| 0 | MD5 |
| 100 | SHA-1 |
| 1400 | SHA-256 |
| 1700 | SHA-512 |
| 1800 | SHA-512crypt (Linux /etc/shadow) |
| 3200 | bcrypt |
| 500 | MD5crypt (Unix) |

---

### VeraCrypt (Storage Encryption)

VeraCrypt is an open-source full-disk and container encryption tool.

**Encryption options:**
- **AES-256** — fastest, hardware-accelerated
- **AES-Twofish-Serpent** — cascade; strongest, slower
- **Hash algorithm for key derivation:** SHA-512 (recommended)

---

## Lab Activities

### Activity 1: Generate and Compare Hashes

```bash
# Create a test file
echo "InfoSec Lab 4 - Hash Demo" > hashtest.txt

# Generate multiple hashes
echo "--- MD5 ---"
openssl dgst -md5    hashtest.txt
md5sum               hashtest.txt

echo "--- SHA-1 ---"
openssl dgst -sha1   hashtest.txt

echo "--- SHA-256 ---"
openssl dgst -sha256 hashtest.txt
sha256sum            hashtest.txt

echo "--- SHA-512 ---"
openssl dgst -sha512 hashtest.txt

# Avalanche effect: change 1 character, observe hash change
echo "InfoSec Lab 4 - Hash Demo " > hashtest2.txt  # added one space
echo "Original SHA-256:"
sha256sum hashtest.txt
echo "Modified SHA-256:"
sha256sum hashtest2.txt
```

### Activity 2: Salted Password Hashing

```bash
# Unsalted MD5 (vulnerable)
echo -n "password123" | md5sum

# OpenSSL salted hash (Linux /etc/shadow style)
openssl passwd -6 -salt "randomsalt99" "password123"

# Generate multiple salted hashes of the same password
openssl passwd -6 "password123"
openssl passwd -6 "password123"
openssl passwd -6 "password123"
# Notice: every output is different (different random salt each time)
```

### Activity 3: Password Cracking with John the Ripper

```bash
# Run the full cracking demo
bash lab4-hashing-password/scripts/john_crack.sh
```

### Activity 4: Hash Identification and Cracking with Hashcat

```bash
bash lab4-hashing-password/scripts/hashcat_crack.sh
```

### Activity 5: SSH Brute Force with Hydra

```bash
bash lab4-hashing-password/scripts/hydra_brute_force.sh
```

### Activity 6: VeraCrypt Container Encryption

```bash
# Create a 100MB encrypted VeraCrypt container
veracrypt --text --create \
    --volume-type=normal \
    /home/kali/secure_vault.vc \
    --size=100M \
    --encryption=AES \
    --hash=SHA-512 \
    --filesystem=FAT \
    --password="StrongP@ss2024!" \
    --pim=0 \
    --keyfiles="" \
    --random-source=/dev/urandom

# Mount the container
sudo mkdir -p /mnt/vault
veracrypt --text \
    --mount /home/kali/secure_vault.vc /mnt/vault \
    --password="StrongP@ss2024!" \
    --pim=0 \
    --keyfiles="" \
    --protect-hidden=no

# Use it like a normal directory
ls /mnt/vault
echo "Secret data" > /mnt/vault/secret.txt

# Dismount
veracrypt --text --dismount /mnt/vault
```

---

## Expected Results

| Activity | Expected Outcome |
|----------|-----------------|
| MD5 vs SHA-256 | MD5: 32 hex chars; SHA-256: 64 hex chars |
| Avalanche effect | 1-bit input change flips ~50% of hash bits |
| Salted hashes | Same password produces different hash each time |
| John the Ripper | Cracks weak passwords from `rockyou.txt` in seconds |
| Hashcat `-m 0` | MD5 of common passwords cracked almost instantly |
| Hydra SSH | Discovers correct password from a small wordlist |
| VeraCrypt | Container mounts as transparent filesystem |

---

## Key Takeaways

1. **MD5 and SHA-1 are broken** — never use them for password storage or digital signatures
2. **Never store plaintext passwords** — always hash with bcrypt, scrypt, or Argon2
3. **Salting is mandatory** — without it, one dictionary hash lookup cracks all identical passwords at once
4. **GPU cracking is 100× faster** — a 6-character MD5 falls in seconds with Hashcat
5. **VeraCrypt provides plausible deniability** — hidden volumes cannot be proven to exist
6. **Defence:** enforce password complexity, use bcrypt/Argon2, rate-limit login attempts
