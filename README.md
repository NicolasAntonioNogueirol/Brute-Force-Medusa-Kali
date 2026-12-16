# images/ — Evidências (prints)

Coloque aqui os **prints da sua própria execução**. Eles já existem nas suas anotações do Notion — basta baixar e salvar nesta pasta com os nomes sugeridos abaixo. Depois, referencie no `README.md` principal ou nos `docs/` com:

```markdown
![descrição](images/nome-do-arquivo.png)
```

## Lista sugerida de prints (na ordem do relatório)

### Ambiente
- `01-ip-metasploitable.png` — saída do `ip a` no Metasploitable 2 (IP do alvo)
- `02-ping-kali-para-m2.png` — `ping` do Kali confirmando conectividade

### Cenário 1 — FTP
- `03-nmap-sv-portas.png` — resultado do `nmap -sV -p 21,22,80,445,139`
- `04-ftp-conexao.png` — conexão FTP aceita (sem credencial ainda)
- `05-wordlists-criadas.png` — arquivos de usuários e senhas
- `06-medusa-ftp-success.png` — Medusa com a mensagem **SUCCESS** no FTP
- `07-ftp-acesso-remoto.png` — acesso remoto validado

### Cenário 2 — DVWA (web)
- `08-dvwa-login.png` — tela de login do DVWA no navegador
- `09-devtools-network.png` — aba Network mostrando `username`/`password`/`Login`
- `10-medusa-dvwa-admin-password.png` — Medusa encontrando `admin` / `password`

### Cenário 3 — SMB + Password Spraying
- `11-enum4linux-usuarios.png` — lista de usuários do `enum4linux -a`
- `12-medusa-smb-1found.png` — Medusa com `1 FOUND` no SMB
- `13-smbclient-acesso.png` — `smbclient` validando o acesso

> **Importante (honestidade do portfólio):** use **somente os seus próprios prints reais**. Onde o relatório deixou `<PREENCHER_COM_SEU_PRINT>` ou `________`, substitua pelos valores exatos que apareceram na sua tela. Não invente resultados — o valor deste repositório é mostrar o que **você** fez.
