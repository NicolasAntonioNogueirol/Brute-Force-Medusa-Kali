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
10. [Estrutura do repositório](#estrutura-do-repositório)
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

Detalhamento completo da teoria em [`docs/01-fundamentos-teoria.md`](docs/01-fundamentos-teoria.md).

---

## Arquitetura do laboratório

Ambiente 100% local, em **VirtualBox**, com **rede host-only** (isolada da internet):

```
            Rede host-only do VirtualBox (ex.: 192.168.56.0/24)
        ┌───────────────────────────────────────────────────────┐
        │                                                         │
   ┌─────────────┐                                     ┌──────────────────┐
   │  Kali Linux │   ───── nmap / medusa / enum4linux ──►  Metasploitable 2 │
   │  (atacante) │                                     │  + DVWA (alvos)    │
   └─────────────┘                                     └──────────────────┘
```

| VM | Papel | IP (confirmar com `ip a`) |
|---|---|---|
| Kali Linux | Máquina atacante (ferramentas nativas) | `192.168.56.x` |
| Metasploitable 2 / DVWA | Alvos vulneráveis | `192.168.56.101` *(valor do meu lab — confirme o seu)* |

Boas práticas que adotei:
- **Snapshot** da VM alvo antes de qualquer alteração (ponto de restauração).
- Descobrir o IP do alvo com `ip a` dentro da própria VM e validar conectividade com `ping`.

Passo a passo de montagem em [`docs/02-ambiente-lab.md`](docs/02-ambiente-lab.md).

---

## Ferramentas de brute force avaliadas

Estudei várias ferramentas nativas do Kali antes de escolher o Medusa como principal. Resumo comparativo (detalhes em [`docs/07-ferramentas.md`](docs/07-ferramentas.md)):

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
`-sV` identifica a **versão** do serviço em cada porta; as portas escolhidas são as mais comuns de FTP (21), SSH (22), HTTP (80) e SMB (139/445). Resultado: serviços abertos e versões expostas → superfície de ataque.

### 2. Confirmar o serviço FTP
```bash
ftp 192.168.56.101
```
O servidor aceita conexão, mas (em tese) **não temos login/senha** — é o que o brute force vai descobrir.

### 3. Criar as wordlists
Arquivos de texto simples, um valor por linha (veja [`wordlists/`](wordlists/)):
- `wordlists/usuarios.txt`
- `wordlists/senhas.txt`

### 4. Ataque com Medusa
```bash
medusa -h 192.168.56.101 -U wordlists/usuarios.txt -P wordlists/senhas.txt -M ftp -t 6
```
- `-h` alvo · `-U`/`-P` arquivos de usuários/senhas · `-M ftp` módulo do protocolo · `-t 6` 6 *threads* (mais velocidade).

**Resultado (meu lab):** o Medusa retornou **mensagem de SUCCESS** para uma combinação válida e listou todas as tentativas.
`Usuário: <PREENCHER_COM_SEU_PRINT>` · `Senha: <PREENCHER_COM_SEU_PRINT>`
> *(O print está em `images/` — ver [`images/README.md`](images/README.md). Preencha com o valor exato que apareceu no seu ataque.)*

### 5. Validar o acesso
```bash
ftp 192.168.56.101
# autenticar com a credencial encontrada → acesso remoto confirmado
```

Detalhes e flags em [`docs/03-cenario-ftp.md`](docs/03-cenario-ftp.md). Script: [`scripts/02_bruteforce_ftp.sh`](scripts/02_bruteforce_ftp.sh).

---

## Cenário 2 — Automação em formulário de login web (DVWA)

**Ideia:** formulários de login são a porta de entrada mais comum das aplicações. Aqui o alvo é o **DVWA**, acessível no mesmo IP.

### 1. Entender a requisição
Acessei no navegador:
```
http://192.168.56.101/dvwa/login.php
```
Abri as **Ferramentas de Desenvolvedor → aba Network**, enviei um login qualquer (`nic` / `123`) e observei a requisição: os campos **`username`**, **`password`** e **`Login`** são enviados ao servidor. Isso me diz exatamente o que o Medusa precisa substituir a cada tentativa.

### 2. Reutilizar as wordlists
As mesmas do Cenário 1 (`wordlists/usuarios.txt` e `wordlists/senhas.txt`).

### 3. Ataque com Medusa (módulo HTTP / formulário)
```bash
medusa -h 192.168.56.101 -U wordlists/usuarios.txt -P wordlists/senhas.txt \
  -M http -m DIR:/dvwa/login.php \
  -m FORM:"username=^USER^&password=^PASS^&Login=Login" \
  -m DENY-SIGNAL:"Login failed" -t 6
```
Lendo os parâmetros (como anotei no curso):
- `-h` → endereço do alvo
- `-U` / `-P` → arquivos de usuários e senhas
- `-M http` → protocolo HTTP
- `-m DIR:` (Page) → caminho da página de login
- `-m FORM:` (form) → corpo da requisição; o Medusa troca `^USER^`/`^PASS^` por cada linha das wordlists
- `-m DENY-SIGNAL:` (Fail) → se a resposta **não** contiver essa frase de falha, o login é considerado válido
- `-t 6` → 6 conexões simultâneas

> **Dica real (fica como observação honesta):** dependendo do nível de segurança do DVWA, o login usa **cookie de sessão** (`PHPSESSID`) e **token anti-CSRF** (`user_token`). No nível *Low* o fluxo acima funciona; em níveis mais altos é preciso passar o cookie e tratar o token. Documentei isso para não dar a entender que "funciona sempre sem ajuste".

**Resultado (meu lab):** credenciais válidas encontradas → **`admin` / `password`**.

Detalhes em [`docs/04-cenario-web-dvwa.md`](docs/04-cenario-web-dvwa.md). Script: [`scripts/03_bruteforce_dvwa.sh`](scripts/03_bruteforce_dvwa.sh).

---

## Cenário 3 — Enumeração SMB + Password Spraying

**Ideia:** simular uma rede corporativa mal configurada. O **SMB** (Server Message Block) serve para compartilhar arquivos, pastas e impressoras e autenticar usuários (no Linux, via **Samba**). Mal configurado, vira vulnerabilidade crítica. Em vez de martelar uma conta (e travá-la), faço **password spraying**: poucas senhas comuns contra **muitos** usuários — silencioso e difícil de detectar.

### 1. Enumerar usuários com enum4linux
```bash
enum4linux -a 192.168.56.101 | tee enum4_output.txt
```
`-a` ativa todas as técnicas de enumeração; `tee` grava a saída (enorme) em arquivo. Depois:
```bash
less enum4_output.txt
```
Daí extraí a **lista de usuários** do sistema — os alvos do spraying.

### 2. Montar as wordlists de SMB
A partir dos usuários enumerados:
- `wordlists/usuarios_smb.txt`
- `wordlists/senhas_smb.txt` (poucas senhas fracas e comuns)

### 3. Password spraying com Medusa
```bash
medusa -h 192.168.56.101 -U wordlists/usuarios_smb.txt -P wordlists/senhas_smb.txt \
  -M smbnt -t 2 -T 50
```
- `-M smbnt` → módulo específico para SMB
- `-t 2` → 2 *threads* por host (devagar, para não disparar alertas)
- `-T 50` → até 50 hosts em paralelo (escala para redes maiores)

**Resultado (meu lab):** **1 credencial válida** (`1 FOUND`).
`Usuário: <PREENCHER_COM_SEU_PRINT>` · `Senha: <PREENCHER_COM_SEU_PRINT>`

### 4. Validar o acesso com smbclient
```bash
smbclient -L //192.168.56.101/ -U <usuario_encontrado>
# ou acessar um compartilhamento específico:
smbclient //192.168.56.101/tmp -U <usuario_encontrado>
```
Acesso confirmado ao compartilhamento.

Detalhes em [`docs/05-cenario-smb-spraying.md`](docs/05-cenario-smb-spraying.md). Script: [`scripts/05_password_spraying_smb.sh`](scripts/05_password_spraying_smb.sh).

---

## Vulnerabilidades encontradas e mitigações

| # | Vulnerabilidade observada | Risco | Mitigação recomendada |
|---|---|---|---|
| 1 | **Senhas fracas / padrão** (FTP, Web e SMB) | Acesso trivial por brute force/dicionário | Política de senha forte (tamanho + complexidade), banir senhas comuns, rotação, cofre de senhas |
| 2 | **Serviços sem bloqueio de tentativas** | Permite milhares de tentativas automatizadas | **Account lockout** / *rate limiting* / `fail2ban` por IP e por conta |
| 3 | **FTP em texto claro** (porta 21) | Credenciais e dados trafegam sem criptografia | Substituir por **SFTP/FTPS**; desativar FTP legado |
| 4 | **Formulário web sem proteção contra automação** | Brute force no login | **CAPTCHA** após N falhas, **MFA**, atraso progressivo, token anti-CSRF, monitorar tentativas |
| 5 | **SMB exposto e mal configurado** | Enumeração de usuários + spraying | Restringir SMB à rede interna/VPN, exigir SMB assinado, desativar enumeração anônima/null session, **MFA** |
| 6 | **Usuários enumeráveis (enum4linux)** | Dá a lista de alvos ao atacante | Desabilitar *null sessions*, limitar RPC/LDAP anônimo, segmentar a rede |

Camadas de defesa que reforçam tudo isso (vistas no curso): **MFA**, **CAPTCHA**, **autenticação federada** (SSO com Google/provedor) e **monitoramento/SIEM** para detectar picos de tentativas. Detalhes em [`docs/06-mitigacoes.md`](docs/06-mitigacoes.md).

---

## Conclusão

O laboratório mostrou, de ponta a ponta, o ciclo **enumerar → explorar → validar → mitigar** em três vetores diferentes (FTP, Web e SMB) com uma única ferramenta central, o **Medusa**. O ponto mais importante não é "quebrar a senha", e sim perceber que **todos os três ataques só funcionam por causa de senhas fracas e serviços sem controles de tentativa** — exatamente o que as mitigações atacam. Entender o lado ofensivo me deixou muito mais preparado para o lado defensivo, que é o foco da minha formação em cibersegurança.

---

## Estrutura do repositório

```
brute-force-medusa-kali/
├── README.md                     ← este relatório
├── LICENSE
├── .gitignore
├── docs/
│   ├── 01-fundamentos-teoria.md  ← teoria (PTES, OSINT, tipos de ataque) — vi e entendi
│   ├── 02-ambiente-lab.md        ← montagem do laboratório (VirtualBox, Kali, M2)
│   ├── 03-cenario-ftp.md
│   ├── 04-cenario-web-dvwa.md
│   ├── 05-cenario-smb-spraying.md
│   ├── 06-mitigacoes.md
│   └── 07-ferramentas.md         ← Medusa vs Hydra vs Ncrack vs John vs WPScan vs Patator
├── wordlists/                    ← listas de usuários e senhas usadas
├── scripts/                      ← scripts reproduzíveis de cada etapa
└── images/                       ← prints das execuções (ver images/README.md)
```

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
