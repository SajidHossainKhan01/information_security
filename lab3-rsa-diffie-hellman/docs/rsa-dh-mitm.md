# Lab 3 — RSA, Diffie-Hellman & Man-in-the-Middle Attack

## Objectives

- Understand asymmetric (public-key) cryptography and how RSA works
- Generate RSA key pairs and perform hybrid encryption
- Implement and understand Diffie-Hellman key exchange
- Simulate a Man-in-the-Middle (MITM) attack against DH
- Understand why DH alone is vulnerable without authentication

---

## Theory

### Symmetric vs Asymmetric Cryptography

| Property | Symmetric (AES) | Asymmetric (RSA) |
|----------|----------------|-----------------|
| Keys | Same key for encrypt & decrypt | Public key encrypts; private key decrypts |
| Speed | Very fast | Slow (100–1000× slower) |
| Key distribution | Hard — must share secret key securely | Easy — public key can be shared openly |
| Data size limit | None | Limited by key size (~245 bytes for 2048-bit RSA) |
| Use case | Bulk data encryption | Key exchange, digital signatures |

---

### RSA (Rivest–Shamir–Adleman)

RSA is the most widely deployed asymmetric algorithm. Its security relies on the **computational difficulty of factoring the product of two large prime numbers**.

**Key Generation:**
1. Choose two large primes: `p` and `q`
2. Compute `n = p × q` (the modulus)
3. Compute Euler's totient: `φ(n) = (p-1)(q-1)`
4. Choose public exponent `e` (commonly `65537`)
5. Compute private exponent `d` such that `d × e ≡ 1 (mod φ(n))`

**Encryption:** `C = M^e mod n`  
**Decryption:** `M = C^d mod n`

**RSA limitations:**
- Can only encrypt data smaller than the key size (~245 bytes for 2048-bit)
- Much slower than AES — not suitable for bulk data
- Solution: **Hybrid Encryption** (RSA encrypts the AES key; AES encrypts the data)

---

### Hybrid Encryption (Digital Envelope)

```
Alice wants to send a large file to Bob securely:

1. Alice generates a random AES-256 session key
2. Alice encrypts the FILE with AES-256-CBC → ciphertext
3. Alice encrypts the AES KEY with Bob's RSA public key → encrypted_key
4. Alice sends: { ciphertext + encrypted_key } to Bob

Bob decrypts:
1. Bob decrypts encrypted_key with his RSA private key → AES session key
2. Bob decrypts ciphertext with AES session key → original file
```

This is exactly how TLS works: RSA/ECDH for key exchange, AES for data.

---

### Diffie-Hellman Key Exchange

DH allows two parties to independently arrive at the same shared secret **without ever transmitting the secret** — even over a completely public channel.

**Algorithm:**
```
Public: prime p, generator g  (known to everyone, including attackers)

Alice:
  Private key:  a  (secret)
  Public key:   A = g^a mod p  (sent to Bob)

Bob:
  Private key:  b  (secret)
  Public key:   B = g^b mod p  (sent to Alice)

Shared secret:
  Alice: S = B^a mod p = (g^b)^a mod p = g^(ab) mod p
  Bob:   S = A^b mod p = (g^a)^b mod p = g^(ab) mod p
  Both arrive at the same S!
```

An eavesdropper sees `p`, `g`, `A`, `B` — but cannot compute `S` without solving the **Discrete Logarithm Problem** (infeasible with large primes).

---

### Man-in-the-Middle (MITM) Attack

**The fundamental weakness of basic DH: no authentication.**

Alice and Bob have no way to verify *who* they are exchanging public keys with. Mallory (the attacker) exploits this:

```
Normal DH:                     MITM Attack:

Alice ←────────→ Bob           Alice ←──────→ Mallory ←──────→ Bob
  A = g^a mod p                   A' = g^m₁ mod p  B' = g^m₂ mod p
  B = g^b mod p
  S = g^ab mod p                  Alice thinks S = S₁  (with Mallory)
                                  Bob   thinks S = S₂  (with Mallory)
                                  Mallory knows both S₁ AND S₂
```

Mallory can now **read and modify all messages** between Alice and Bob. Neither party knows the communication is compromised.

**Mitigations:**
- TLS: server identity authenticated by a Certificate Authority (CA)
- SSH: host key fingerprint verified on first connection (TOFU)
- Authenticated DH (DHE) with digital signatures
- Certificate pinning in mobile apps

---

## Lab Activities

### Activity 1: RSA Key Pair Generation

```bash
# Generate RSA-2048 private key
openssl genpkey -algorithm RSA -out rsa_private.pem -pkeyopt rsa_keygen_bits:2048

# Extract the public key
openssl rsa -pubout -in rsa_private.pem -out rsa_public.pem

# Inspect the key
openssl rsa -in rsa_private.pem -text -noout

# View key sizes
ls -lh rsa_private.pem rsa_public.pem
```

### Activity 2: Demonstrate RSA Size Limitation

```bash
# Create a 10 MB file
dd if=/dev/urandom of=large_file.bin bs=1M count=10

# Try to RSA-encrypt it directly (will fail)
openssl pkeyutl -encrypt -pubin -inkey rsa_public.pem \
    -in large_file.bin -out encrypted_rsa.bin
# ERROR: RSA cannot encrypt data larger than ~245 bytes
```

### Activity 3: Hybrid Encryption

```bash
# Run the full hybrid encryption demo
bash lab3-rsa-diffie-hellman/scripts/rsa_hybrid_encryption.sh
```

### Activity 4: Diffie-Hellman Simulation

```bash
python3 lab3-rsa-diffie-hellman/scripts/dh_key_exchange.py
```

**Expected output:**
```
Public parameters: p=23, g=5
Alice private key (a) = 6
Bob   private key (b) = 15
Alice public key  (A) = 8
Bob   public key  (B) = 19
Alice shared secret   = 2
Bob   shared secret   = 2   ✅ match
```

### Activity 5: MITM Attack Simulation

```bash
python3 lab3-rsa-diffie-hellman/scripts/mitm_simulation.py
```

---

## Key Takeaways

1. **RSA cannot encrypt large data** — use hybrid encryption (RSA wraps AES key)
2. **DH solves key distribution** — shared secret derived without transmitting it
3. **DH without authentication is vulnerable to MITM** — always authenticate!
4. **TLS combines all three** — DH/ECDH for key exchange, RSA/ECDSA for auth, AES for data
5. **2048-bit RSA minimum** in production; prefer 4096-bit or ECDSA P-256
