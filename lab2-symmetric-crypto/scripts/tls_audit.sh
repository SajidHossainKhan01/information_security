#!/usr/bin/env bash
# =============================================================================
# tls_audit.sh
# Lab 2: TLS Configuration Audit using sslscan and sslyze
# Usage: bash tls_audit.sh [target:port]
# Example: bash tls_audit.sh badssl.com:443
# =============================================================================
set -euo pipefail

TARGET="${1:-badssl.com:443}"

echo "========================================"
echo "  Lab 2: TLS Audit — $TARGET"
echo "========================================"

# ── sslscan ───────────────────────────────────────────────────────────────────
if command -v sslscan >/dev/null 2>&1; then
    echo ""
    echo "[sslscan] Full scan:"
    sslscan "$TARGET"

    echo ""
    echo "[sslscan] Deprecated protocols (TLSv1.0, TLSv1.1, SSLv3):"
    sslscan "$TARGET" | grep -iE "TLSv1\.0|TLSv1\.1|SSLv3|SSLv2" || echo "  None found (good)"

    echo ""
    echo "[sslscan] Weak / insecure ciphers:"
    sslscan "$TARGET" | grep -iE "RC4|3DES|DES|EXPORT|NULL|LOW|WEAK|MD5" || echo "  None found (good)"

    echo ""
    echo "[sslscan] Known vulnerabilities:"
    sslscan "$TARGET" | grep -iE "Heartbleed|POODLE|FREAK|DROWN|Logjam|BEAST" || echo "  None detected"

    echo ""
    echo "[sslscan] Certificate details:"
    sslscan "$TARGET" | grep -E "Subject:|Issuer:|Not After|Not Before|Serial" || true

    echo ""
    echo "[sslscan] Perfect Forward Secrecy (ECDHE/DHE ciphers):"
    sslscan "$TARGET" | grep -E "ECDHE|DHE" | head -5 || echo "  No PFS ciphers found"
else
    echo "sslscan not installed. Run: sudo apt install sslscan"
fi

# ── sslyze ────────────────────────────────────────────────────────────────────
echo ""
if command -v sslyze >/dev/null 2>&1; then
    echo "[sslyze] Quick triage:"
    sslyze "$TARGET"

    echo ""
    echo "[sslyze] Certificate deep-dive:"
    sslyze --certinfo "$TARGET"
else
    echo "sslyze not installed. Run: pip install sslyze"
fi

echo ""
echo "Audit complete for $TARGET"
