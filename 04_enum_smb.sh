#!/usr/bin/env bash
# 04 - Enumeração SMB com enum4linux
# Uso: ./04_enum_smb.sh [IP_DO_ALVO]
# Laboratório controlado e autorizado (VirtualBox host-only) — uso educacional.

set -euo pipefail
TARGET="${1:-192.168.56.101}"
OUT="enum4_output.txt"

echo "[*] enum4linux -a em $TARGET (saída em $OUT)"
enum4linux -a "$TARGET" | tee "$OUT"

echo
echo "[*] Para ler a saída:"
echo "    less $OUT"
echo "[*] Extraia a lista de usuários e monte wordlists/usuarios_smb.txt"
