#!/usr/bin/env bash
# 01 - Enumeração do alvo com Nmap
# Uso: ./01_enum_nmap.sh [IP_DO_ALVO]
# Laboratório controlado e autorizado (VirtualBox host-only) — uso educacional.

set -euo pipefail
TARGET="${1:-192.168.56.101}"

echo "[*] Enumerando $TARGET (portas comuns FTP/SSH/HTTP/SMB)..."
nmap -sV -p 21,22,80,445,139 "$TARGET"

echo
echo "[*] (Opcional) Detecção de SO e varredura de faixa de portas:"
echo "    nmap -sV -O $TARGET"
echo "    nmap -sV -p 21-445 $TARGET"
