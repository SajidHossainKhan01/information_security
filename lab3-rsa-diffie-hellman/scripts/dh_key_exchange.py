#!/usr/bin/env python3
"""
dh_key_exchange.py
==================
Lab 3: Diffie-Hellman Key Exchange Simulation

Demonstrates how two parties (Alice and Bob) derive the same shared
secret key over a public channel without ever transmitting the secret.

Usage: python3 dh_key_exchange.py
"""

import random
import hashlib

# =============================================================================
# DH Parameters — in production use NIST P-256 or RFC 3526 groups.
# These small values are for demonstration only.
# =============================================================================

# Public prime (p) and generator (g) — agreed upon openly
P = 23   # Prime modulus (use 2048-bit in production)
G = 5    # Generator / primitive root

def dh_key_exchange():
    print("=" * 60)
    print("  Lab 3: Diffie-Hellman Key Exchange")
    print("=" * 60)
    print(f"\nPublic parameters:")
    print(f"  Prime (p) = {P}")
    print(f"  Generator (g) = {G}")

    # ── Step 1: Each party generates a private key ────────────────────────────
    alice_private = random.randint(2, P - 2)
    bob_private   = random.randint(2, P - 2)

    print(f"\nPrivate keys (kept secret — never transmitted):")
    print(f"  Alice private key (a) = {alice_private}")
    print(f"  Bob   private key (b) = {bob_private}")

    # ── Step 2: Each party computes a public key ──────────────────────────────
    # Public key = g^private mod p
    alice_public = pow(G, alice_private, P)
    bob_public   = pow(G, bob_private, P)

    print(f"\nPublic keys (exchanged openly over insecure channel):")
    print(f"  Alice public key (A = g^a mod p) = {alice_public}")
    print(f"  Bob   public key (B = g^b mod p) = {bob_public}")

    # ── Step 3: Each party computes the shared secret ─────────────────────────
    # Alice: B^a mod p
    # Bob:   A^b mod p
    # Both arrive at: g^(a*b) mod p
    alice_shared = pow(bob_public,   alice_private, P)
    bob_shared   = pow(alice_public, bob_private,   P)

    print(f"\nShared secret computation:")
    print(f"  Alice computes: B^a mod p = {bob_public}^{alice_private} mod {P} = {alice_shared}")
    print(f"  Bob   computes: A^b mod p = {alice_public}^{bob_private} mod {P} = {bob_shared}")

    # ── Step 4: Verify both parties have the same secret ─────────────────────
    print(f"\nVerification:")
    if alice_shared == bob_shared:
        print(f"  ✅ Shared secret matches: {alice_shared}")
        # Derive a proper symmetric key from the shared secret
        key = hashlib.sha256(str(alice_shared).encode()).hexdigest()
        print(f"  Derived AES key (SHA-256): {key}")
    else:
        print(f"  ❌ MISMATCH — Alice={alice_shared}, Bob={bob_shared}")

    print(f"\nSecurity note:")
    print(f"  An eavesdropper who sees p={P}, g={G},")
    print(f"  A={alice_public}, B={bob_public}")
    print(f"  cannot compute the shared secret without solving the")
    print(f"  Discrete Logarithm Problem (computationally infeasible")
    print(f"  with large primes — e.g., RFC 3526 Group 14 = 2048-bit).")

    return alice_shared


if __name__ == "__main__":
    dh_key_exchange()
