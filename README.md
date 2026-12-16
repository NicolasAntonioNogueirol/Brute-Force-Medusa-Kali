# Simulando um Ataque de Brute Force de Senhas com Medusa e Kali Linux

> **Desafio de Projeto 1 — Bootcamp Santander Cyber-segurança (DIO)**
> Projeto prático de pentest em ambiente controlado e autorizado, documentando a simulação de ataques de força bruta com **Medusa** e **Kali Linux** contra **Metasploitable 2** e **DVWA**, com a respectiva análise de vulnerabilidades e recomendações de mitigação.

---

## Aviso legal e ético

Todo o conteúdo deste repositório foi produzido **exclusivamente para fins educacionais**, dentro de um **laboratório isolado e de minha propriedade**, montado em máquinas virtuais numa **rede host-only** no VirtualBox (sem contato com a internet ou com qualquer sistema de terceiros). Os alvos — **Metasploitable 2** e **DVWA (Damn Vulnerable Web Application)** — são sistemas **intencionalmente vulneráveis**, criados justamente para treino de segurança ofensiva e defensiva.

Executar as técnicas aqui descritas contra qualquer sistema sem **autorização formal e por escrito** é crime (no Brasil, enquadra-se entre outros na Lei nº 12.737/2012 — "Lei Carolina Dieckmann" — e no art. 154-A do Código Penal). O objetivo deste trabalho é **entender como o ataque funciona para saber defender**.

---

## Sumário

1. [Objetivo do desafio](#objetivo-do-desafio)
2. [Da teoria à prática](#da-teoria-à-prática-o-que-vi-entendi-e-apliquei)
3. [Arquitetura do laboratório](#arquitetura-do-laboratório)
4. [Ferramentas de brute force avaliadas](#ferramentas-de-brute-force-avaliadas)
5. [Cenário 1 — Força bruta em FTP](#cenário-1--força-bruta-em-ftp-metasploitable-2)
6. [Cenário 2 — Automação em formulário web](#cenário-2--automação-em-formulário-de-login-web-dvwa)
7. [Cenário 3 — Enumeração SMB + Password Spraying](#cenário-3--enumeração-smb--password-spraying)
8. [Vulnerabilidades encontradas e mitigações](#vulnerabilidades-encontradas-e-mitigações)
9. [Conclusão](#conclusão)
10. [Arquivos do repositório](#arquivos-do-repositório)
11. [Referências](#referências)

---

## Objetivo do desafio

- Compreender, na prática, como funciona um ataque de força bruta sobre serviços **FTP**, **formulários Web** e **SMB**.
- Usar o **Kali Linux** e o **Medusa** para auditar credenciais num ambiente controlado.
- Documentar o processo de forma clara e reproduzível (wordlists, comandos, validação de acesso).
- **Reconhecer as vulnerabilidades** exploradas e **propor mitigações**.
- Usar o **GitHub como portfólio técnico**.

---

## Da teoria à prática: o que vi, entendi e apliquei

Este desafio consolidou conceitos que estudei antes, tanto na graduação (ADS) quanto nos módulos anteriores do bootcamp. A tabela liga **o que vi na teoria** → **como apliquei neste projeto**:

| Conceito estudado (teoria) | Onde vi | Como apliquei neste desafio |
|---|---|---|
| Ataque de **força bruta** e ataque de **dicionário** | Anotações da faculdade (tipos de ataque) e módulo do bootcamp | Rodei os dois modos com o Medusa a partir de wordlists |
| Fase de **exploração do PTES** — quebra de senha em serviços como SSH, SMTP e **FTP** | Anotações da faculdade (metodologia de pentest) | Executei a exploração de FTP após enumerar o alvo |
| **Enumeração** de serviços e versões com **Nmap** | Módulo de enumeração do bootcamp | `nmap -sV` para mapear portas 21/22/80/139/445 antes de atacar |
| **OSINT** e coleta de informação | Módulo de OSINT do bootcamp | Base do raciocínio do ataque **híbrido** (dados do alvo alimentam a wordlist) |
| **Password Spraying** e **Credential Stuffing** | Módulo de brute force do bootcamp | Spraying de SMB testando poucas senhas comuns em vários usuários sem travar contas |
| Defesas: **MFA, CAPTCHA, lockout, autenticação federada** | Módulo de brute force do bootcamp | Base da seção de [mitigações](#vulnerabilidades-encontradas-e-mitigações) |

> Resumo em uma frase: **a teoria explicou "por que" o ataque funciona; este laboratório mostrou "como", e a parte de mitigação fecha o ciclo mostrando "como impedir".**

Detalhamento completo da teoria em [`01-fundamentos-teoria.md`](01-fundamentos-teoria.md).

---

## Arquitetura do laboratório

Ambiente 100% local, em **VirtualBox**, com **rede host-only** (isolada da internet):

```
            Rede host-only do VirtualBox (192.168.56.0/24)
        ┌───────────────────────────────────────────────────────┐
        │                                                         │
   ┌─────────────┐                                     ┌──────────────────┐
   │  Kali Linux │   ───── nmap / medusa / enum4linux ──►  Metasploitable 2 │
   │  (atacante) │                                     │  + DVWA (alvos)    │
   └─────────────┘                                     └──────────────────┘
```

| VM | Papel | IP |
|---|---|---|
| Kali Linux | Máquina atacante (ferramentas nativas) | `192.168.56.x` |
| Metasploitable 2 / DVWA | Alvos vulneráveis | `192.168.56.101` |

Descobri o IP do alvo com `ip a` dentro da própria VM (e tirei um **snapshot** antes de começar):

![ip a no Metasploitable 2](01-ip-metasploitable.png)

Validando a conectividade a partir do Kali:

![ping do Kali para o alvo](02-ping-kali.png)

Passo a passo de montagem em [`02-ambiente-lab.md`](02-ambiente-lab.md).

---

## Ferramentas de brute force avaliadas

Estudei várias ferramentas nativas do Kali antes de escolher o Medusa como principal. Resumo comparativo (detalhes em [`07-ferramentas.md`](07-ferramentas.md)):

| Ferramenta | Foco | Observação |
|---|---|---|
| **Medusa** ⭐ | Brute force em rede (SSH, FTP, HTTP, SMB, Telnet…) | Nativa do Kali, **alta velocidade** e boa escalabilidade, simples de usar — **a escolhida** |
| **Hydra** | 50+ protocolos, inclusive bancos (MySQL, PostgreSQL) | Muito usada em ataques de rede em tempo real |
| **Ncrack** | Serviços em rede, otimizada para banda, modo *stealth* | Da equipe do Nmap; fraca com páginas web complexas (tokens) |
| **John the Ripper** | Quebra **offline** (a partir de hashes) | Ótima para forense; não ataca serviço em rede |
| **WPScan** | Auditoria específica de **WordPress** | Base de vulnerabilidades conhecidas; limitada ao WP |
| **Patator** | Modular e altamente configurável | Para usuários mais experientes |

---

## Cenário 1 — Força bruta em FTP (Metasploitable 2)

**Ideia:** o Metasploitable 2 expõe um serviço **FTP** antigo. Vou enumerar, confirmar que o serviço aceita conexões e descobrir credenciais válidas por força bruta.

### 1. Enumeração com Nmap
```bash
nmap -sV -p 21,22,80,445,139 192.168.56.101
```
`-sV` identifica a **versão** do serviço em cada porta. O scan revelou serviços antigos e expostos:

![Enumeração com nmap -sV](03-nmap-enumeracao.png)

| Porta | Serviço | Versão detectada |
|---|---|---|
| 21/tcp | ftp | **vsftpd 2.3.4** |
| 22/tcp | ssh | OpenSSH 4.7p1 |
| 80/tcp | http | Apache httpd 2.2.8 |
| 139,445/tcp | netbios-ssn | Samba smbd 3.X |

### 2. Confirmar o serviço FTP
Tentei um login manual qualquer (`admin`) só para confirmar que o serviço responde — e, como esperado, sem credencial válida o acesso é negado:

![Tentativa manual de FTP negada](04-ftp-login-failed.png)

### 3. Wordlists
Arquivos de texto simples, um valor por linha: [`usuarios.txt`](usuarios.txt) e [`senhas.txt`](senhas.txt).

### 4. Ataque com Medusa
```bash
medusa -h 192.168.56.101 -U usuarios.txt -P senhas.txt -M ftp -t 6
```
- `-h` alvo · `-U`/`-P` arquivos de usuários/senhas · `-M ftp` módulo do protocolo · `-t 6` 6 *threads*.

**Resultado:** o Medusa encontrou uma credencial válida — **`msfadmin` / `msfadmin`**:

![Medusa encontrando credencial FTP](05-medusa-ftp-success.png)

```
ACCOUNT FOUND: [ftp] Host: 192.168.56.101 User: msfadmin Password: msfadmin [SUCCESS]
```

Com essa credencial, o acesso remoto ao FTP é confirmado. Detalhes e flags em [`03-cenario-ftp.md`](03-cenario-ftp.md). Script: [`02_bruteforce_ftp.sh`](02_bruteforce_ftp.sh).

---

## Cenário 2 — Automação em formulário de login web (DVWA)

**Ideia:** formulários de login são a porta de entrada mais comum das aplicações. Aqui o alvo é o **DVWA**, acessível no mesmo IP.

### 1. A aplicação
Acessei no navegador `http://192.168.56.101/dvwa/login.php`:

![Tela de login do DVWA](06-dvwa-login.png)

### 2. Entender a requisição
Abri as **Ferramentas de Desenvolvedor → aba Network** e observei a requisição de login: a página envia os campos **`username`**, **`password`** e **`Login`** ao servidor. É exatamente isso que o Medusa precisa substituir a cada tentativa:

![DevTools mostrando a requisição de login](07-dvwa-devtools-network.png)

### 3. Ataque com Medusa (módulo HTTP / formulário)
Reutilizando as mesmas wordlists do Cenário 1:
```bash
medusa -h 192.168.56.101 -U usuarios.txt -P senhas.txt \
  -M http -m PAGE:'/dvwa/login.php' \
  -m FORM:'username=^USER^&password=^PASS^&Login=Login' \
  -m 'FAIL=Login failed' -t 6
```
Lendo os parâmetros (como anotei no curso):
- `-M http` → protocolo HTTP
- `-m PAGE:` → caminho da página de login
- `-m FORM:` → corpo da requisição; o Medusa troca `^USER^`/`^PASS^` por cada linha das wordlists
- `-m 'FAIL=Login failed'` → se a resposta **não** contiver essa frase, o login é considerado válido
- `-t 6` → 6 conexões simultâneas

![Comando do Medusa contra o DVWA](08-medusa-dvwa.png)

**Resultado:** credenciais válidas encontradas → **`admin` / `password`**.

> **Observação honesta:** aqui o DVWA estava no nível de segurança *Low*. Em *Medium/High* o login exige **cookie de sessão** (`PHPSESSID`) e **token anti-CSRF** (`user_token`) que mudam a cada carregamento, e seria preciso capturar o cookie e tratar o token. Registro isso para não dar a entender que o comando funciona em qualquer configuração sem ajuste.

Detalhes em [`04-cenario-web-dvwa.md`](04-cenario-web-dvwa.md). Script: [`03_bruteforce_dvwa.sh`](03_bruteforce_dvwa.sh).

---

## Cenário 3 — Enumeração SMB + Password Spraying

**Ideia:** simular uma rede corporativa mal configurada. O **SMB** (Server Message Block) serve para compartilhar arquivos, pastas e impressoras e autenticar usuários (no Linux, via **Samba**). Mal configurado, vira vulnerabilidade crítica. Em vez de martelar uma conta (e travá-la), faço **password spraying**: poucas senhas comuns contra **muitos** usuários — silencioso e difícil de detectar.

### 1. Enumerar usuários com enum4linux
```bash
enum4linux -a 192.168.56.101 | tee enum4_output.txt
```
`-a` ativa todas as técnicas de enumeração; `tee` grava a saída em arquivo. A enumeração devolveu a **lista de usuários** do sistema (os alvos do spraying):

![Usuários enumerados com enum4linux](09-enum4linux-usuarios.png)

### 2. Wordlists de SMB
A partir dos usuários enumerados: [`usuarios_smb.txt`](usuarios_smb.txt) e [`senhas_smb.txt`](senhas_smb.txt).

### 3. Password spraying com Medusa
```bash
medusa -h 192.168.56.101 -U usuarios_smb.txt -P senhas_smb.txt \
  -M smbnt -t 2 -T 50
```
- `-M smbnt` → módulo específico para SMB
- `-t 2` → 2 *threads* por host (devagar, para não disparar alertas)
- `-T 50` → até 50 hosts em paralelo (escala para redes maiores)

**Resultado:** credencial válida encontrada — **`msfadmin` / `msfadmin`**, com acesso a `ADMIN$`:

![Medusa encontrando credencial SMB](10-medusa-smb-success.png)

```
ACCOUNT FOUND: [smbnt] Host: 192.168.56.101 User: msfadmin Password: msfadmin [SUCCESS (ADMIN$ - Access Allowed)]
```

### 4. Validar o acesso com smbclient
```bash
smbclient -L //192.168.56.101/ -U msfadmin
```
Acesso confirmado, com os compartilhamentos listados (`print$`, `tmp`, `opt`, `IPC$`, `ADMIN$`, `msfadmin`):

![smbclient validando o acesso](11-smbclient-acesso.png)

Detalhes em [`05-cenario-smb-spraying.md`](05-cenario-smb-spraying.md). Script: [`05_password_spraying_smb.sh`](05_password_spraying_smb.sh).

---

## Vulnerabilidades encontradas e mitigações

| # | Vulnerabilidade observada | Risco | Mitigação recomendada |
|---|---|---|---|
| 1 | **Senhas fracas / padrão** (`msfadmin/msfadmin`, `admin/password`) | Acesso trivial por brute force/dicionário | Política de senha forte (tamanho + complexidade), banir senhas comuns, rotação, cofre de senhas |
| 2 | **Serviços sem bloqueio de tentativas** | Permite milhares de tentativas automatizadas | **Account lockout** / *rate limiting* / `fail2ban` por IP e por conta |
| 3 | **FTP em texto claro — vsftpd 2.3.4** (porta 21) | Credenciais e dados trafegam sem criptografia; versão com vulnerabilidades conhecidas | Substituir por **SFTP/FTPS**; desativar FTP legado; atualizar |
| 4 | **Formulário web sem proteção contra automação** | Brute force no login | **CAPTCHA** após N falhas, **MFA**, atraso progressivo, token anti-CSRF, monitorar tentativas |
| 5 | **SMB exposto e mal configurado** (acesso a `ADMIN$`) | Enumeração de usuários + spraying + acesso administrativo | Restringir SMB à rede interna/VPN, exigir SMB assinado, desativar enumeração anônima/null session, **MFA** |
| 6 | **Usuários enumeráveis (enum4linux)** | Dá a lista de alvos ao atacante | Desabilitar *null sessions*, limitar RPC/LDAP anônimo, segmentar a rede |

Camadas de defesa que reforçam tudo isso (vistas no curso): **MFA**, **CAPTCHA**, **autenticação federada** (SSO com Google/provedor) e **monitoramento/SIEM** para detectar picos de tentativas. Detalhes em [`06-mitigacoes.md`](06-mitigacoes.md).

---

## Conclusão

O laboratório mostrou, de ponta a ponta, o ciclo **enumerar → explorar → validar → mitigar** em três vetores diferentes (FTP, Web e SMB) com uma única ferramenta central, o **Medusa**. O ponto mais importante não é "quebrar a senha", e sim perceber que **os três ataques só funcionaram por causa de senhas fracas/padrão e serviços sem controles de tentativa** — exatamente o que as mitigações atacam. Entender o lado ofensivo me deixou muito mais preparado para o lado defensivo, que é o foco da minha formação em cibersegurança.

---

## Arquivos do repositório

**Relatório e teoria**
- [`README.md`](README.md) — este relatório
- [`01-fundamentos-teoria.md`](01-fundamentos-teoria.md) — teoria (PTES, OSINT, tipos de ataque)
- [`02-ambiente-lab.md`](02-ambiente-lab.md) — montagem do laboratório
- [`03-cenario-ftp.md`](03-cenario-ftp.md) · [`04-cenario-web-dvwa.md`](04-cenario-web-dvwa.md) · [`05-cenario-smb-spraying.md`](05-cenario-smb-spraying.md) — os três cenários
- [`06-mitigacoes.md`](06-mitigacoes.md) — vulnerabilidades e defesas
- [`07-ferramentas.md`](07-ferramentas.md) — comparativo de ferramentas

**Scripts:** `01_enum_nmap.sh` · `02_bruteforce_ftp.sh` · `03_bruteforce_dvwa.sh` · `04_enum_smb.sh` · `05_password_spraying_smb.sh`
**Wordlists:** `usuarios.txt` · `senhas.txt` · `usuarios_smb.txt` · `senhas_smb.txt`
**Evidências (prints):** `01-ip-metasploitable.png` … `11-smbclient-acesso.png`

---

## Referências

- Kali Linux — documentação oficial: <https://www.kali.org/docs/>
- Medusa (tools.kali.org): <https://www.kali.org/tools/medusa/>
- DVWA — Damn Vulnerable Web Application: <https://github.com/digininja/DVWA>
- Metasploitable 2 (Rapid7): <https://docs.rapid7.com/metasploit/metasploitable-2/>
- Nmap — documentação oficial: <https://nmap.org/book/man.html>
- PTES — Penetration Testing Execution Standard: <http://www.pentest-standard.org/>
- OSINT Framework: <https://osintframework.com/>

---

*Autor: Nicolas Antonio Nogueirol · Desafio de Projeto 1 — Bootcamp Santander Cyber-segurança (DIO) · 2026*
