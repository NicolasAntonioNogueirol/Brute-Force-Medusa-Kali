# 02 — Montagem do laboratório

Ambiente isolado em **VirtualBox**, com **rede host-only** (sem internet, sem contato com terceiros).

## VMs

| VM | Papel | Fonte |
|---|---|---|
| **Kali Linux** | Atacante (nmap, medusa, enum4linux, smbclient — todos nativos) | <https://www.kali.org/get-kali/> |
| **Metasploitable 2** | Alvo vulnerável (FTP, SSH, HTTP, Samba, MySQL…) + **DVWA** | <https://docs.rapid7.com/metasploit/metasploitable-2/> |

## Passos

1. **Criar a VM do Metasploitable 2** a partir da imagem, na mesma rede host-only do Kali.
2. **Snapshot** da VM alvo antes de qualquer alteração — ponto de restauração para repetir o lab do zero.
3. Descobrir o IP do alvo, **dentro da VM alvo**:
   ```bash
   ip a        # procurar o endereço em "inet" (ex.: 192.168.56.101)
   ```
4. **Validar conectividade** a partir do Kali:
   ```bash
   ping -c 4 192.168.56.101
   ```

## Rede

```
Rede host-only VirtualBox — ex.: 192.168.56.0/24 (isolada)
  Kali (atacante) 192.168.56.x  ──►  Metasploitable2 / DVWA  192.168.56.101
```

> **Importante:** `192.168.56.101` é o IP do **meu** laboratório (apareceu, inclusive, na URL do DVWA que usei). Confirme o IP do seu alvo com `ip a` e ajuste os comandos/scripts.

## Observação sobre o DVWA

O DVWA é servido pelo Apache do próprio Metasploitable 2 e foi acessado em:
```
http://192.168.56.101/dvwa/login.php
```
O nível de segurança do DVWA (*Low/Medium/High*) muda o comportamento do formulário de login — ver `04-cenario-web-dvwa.md`.
