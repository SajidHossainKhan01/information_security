#!/usr/bin/env python3
"""
mitm_simulation.py
==================
Lab 3: Man-in-the-Middle (MITM) Attack on Diffie-Hellman Key Exchange

Demonstrates how an attacker (Mallory) sitting between Alice and Bob
can intercept the DH exchange, establish separate shared secrets with
each party, and silently read/modify all messages.

Usage: python3 mitm_simulation.py
"""

import random
import hashlib


# =============================================================================
# DH Parameters (small values for demonstration only)
# =============================================================================
P = 23  # Prime modulus
G = 5   # Generator


def derive_key(shared_secret: int) -> str:
    """Derive a symmetric key from the DH shared secret."""
    return hashlib.sha256(str(shared_secret).encode()).hexdigest()[:16]


def simulate_mitm():
    print("=" * 65)
    print("  Lab 3: MITM Attack on Diffie-Hellman Key Exchange")
    print("=" * 65)
    print(f"\nPublic DH parameters: p={P}, g={G}")

    # ── Legitimate parties generate private keys ───────────────────────────────
    alice_private   = random.randint(2, P - 2)
    bob_private     = random.randint(2, P - 2)
    # Attacker's two private keys — one for each side
    mallory_priv_a  = random.randint(2, P - 2)   # used with Alice
    mallory_priv_b  = random.randint(2, P - 2)   # used with Bob

    print(f"\n[Legitimate] Private keys:")
    print(f"  Alice private key   = {alice_private}")
    print(f"  Bob   private key   = {bob_private}")

    # ── Legitimate parties compute public keys ─────────────────────────────────
    alice_public = pow(G, alice_private, P)
    bob_public   = pow(G, bob_private,   P)

    # ── Mallory computes her own public keys ───────────────────────────────────
    mallory_pub_a = pow(G, mallory_priv_a, P)   # sent to Bob pretending to be Alice
    mallory_pub_b = pow(G, mallory_priv_b, P)   # sent to Alice pretending to be Bob

    print(f"\n[Mallory MITM] Interception in progress ...")
    print(f"  Alice's real public key  : {alice_public}")
    print(f"  Mallory replaces it with : {mallory_pub_b}  (sent to Bob)")
    print(f"  Bob's real public key    : {bob_public}")
    print(f"  Mallory replaces it with : {mallory_pub_a}  (sent to Alice)")

    # ── Alice computes shared secret with what she thinks is Bob ───────────────
    # Alice received mallory_pub_b (thinking it's Bob's)
    alice_shared = pow(mallory_pub_b, alice_private, P)

    # ── Bob computes shared secret with what he thinks is Alice ───────────────
    # Bob received mallory_pub_a (thinking it's Alice's)
    bob_shared = pow(mallory_pub_a, bob_private, P)

    # ── Mallory computes both shared secrets ───────────────────────────────────
    mallory_shared_alice = pow(alice_public, mallory_priv_b, P)   # Mallory ↔ Alice
    mallory_shared_bob   = pow(bob_public,   mallory_priv_a, P)   # Mallory ↔ Bob

    print(f"\n[Shared Secrets After MITM]")
    print(f"  Alice thinks shared secret = {alice_shared}")
    print(f"  Mallory knows (Alice side) = {mallory_shared_alice}")
    print(f"  Bob   thinks shared secret = {bob_shared}")
    print(f"  Mallory knows (Bob side)   = {mallory_shared_bob}")

    print(f"\n[Key Derivation]")
    alice_key   = derive_key(alice_shared)
    bob_key     = derive_key(bob_shared)
    m_alice_key = derive_key(mallory_shared_alice)
    m_bob_key   = derive_key(mallory_shared_bob)

    print(f"  Alice's key              : {alice_key}")
    print(f"  Mallory's key (→ Alice)  : {m_alice_key}")
    print(f"  Bob's key                : {bob_key}")
    print(f"  Mallory's key (→ Bob)    : {m_bob_key}")

    # ── Show the MITM in action ────────────────────────────────────────────────
    print(f"\n[MITM Communication Flow]")
    plaintext = "Transfer $10,000 to Bob's account"
    print(f"  Alice wants to send: \"{plaintext}\"")

    if alice_key == m_alice_key:
        print(f"\n  ✅ Mallory can decrypt Alice's messages (same key).")
        tampered = "Transfer $10,000 to MALLORY's account"
        print(f"  Mallory re-encrypts (tampered): \"{tampered}\"")
        print(f"  Bob receives (and trusts): \"{tampered}\"")
    else:
        print(f"\n  ⚠️  Key mismatch — check DH parameters.")

    # ── Why this works ─────────────────────────────────────────────────────────
    print(f"\n[Why the MITM Succeeds]")
    print(f"  Basic DH has NO AUTHENTICATION.")
    print(f"  Alice and Bob have no way to verify they are talking to each other.")
    print(f"  Mallory intercepts both public keys and substitutes her own.")

    print(f"\n[Mitigations]")
    print(f"  1. Authenticated DH (DHE with digital signatures)")
    print(f"  2. TLS certificates — server identity is verified by a trusted CA")
    print(f"  3. SSH host key fingerprint verification on first connection")
    print(f"  4. Certificate pinning in mobile applications")


if __name__ == "__main__":
    simulate_mitm()
