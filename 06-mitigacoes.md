# 06 — Vulnerabilidades e mitigações

Como o foco da minha formação é **defesa**, esta é a seção mais importante: para cada falha explorada, o controle que a neutraliza.

## Mapa vulnerabilidade → mitigação

### 1. Senhas fracas ou padrão (FTP, Web, SMB)
- Política de senha forte: comprimento mínimo (12+), complexidade e proibição de senhas comuns (listas de *blocklist*).
- Gerenciador/cofre de senhas; rotação quando houver suspeita de vazamento.
- Verificação contra bases de vazamento (ex.: *HaveIBeenPwned*).

### 2. Ausência de bloqueio de tentativas
- **Account lockout**: bloqueio temporário após N falhas.
- **Rate limiting** por IP e por conta.
- `fail2ban` monitorando logs de FTP/SSH/HTTP e banindo IPs abusivos.

### 3. FTP em texto claro (porta 21)
- Migrar para **SFTP** (sobre SSH) ou **FTPS** (sobre TLS).
- Desativar o serviço FTP legado se não for essencial.

### 4. Formulário web sem proteção contra automação
- **MFA** (segundo fator) — mesmo com a senha certa, o acesso não se completa.
- **CAPTCHA** após algumas falhas, quebrando scripts automatizados.
- **Atraso progressivo** entre tentativas.
- **Token anti-CSRF** por requisição + cookie de sessão.
- Monitorar e alertar sobre picos de tentativas de login.

### 5. SMB exposto e mal configurado
- Restringir SMB à rede interna / exigir **VPN**.
- Exigir **SMB signing** e desativar protocolos antigos (SMBv1).
- Desativar **null sessions** e enumeração anônima.
- **MFA** onde aplicável; segmentação de rede.

### 6. Usuários enumeráveis (enum4linux)
- Desabilitar *null sessions* e acesso anônimo a RPC/LDAP.
- Limitar quais informações o serviço expõe sem autenticação.
- Segmentar a rede para reduzir o alcance de quem já entrou.

## Camadas transversais (defense in depth)
- **MFA** em todos os serviços sensíveis.
- **CAPTCHA** e **autenticação federada/SSO** para elevar o custo do brute force direto.
- **Monitoramento/SIEM** para detectar spraying e tentativas distribuídas (que, por serem lentas, escapam de regras simples).
- **Princípio do menor privilégio**: mesmo com uma conta comprometida, o estrago fica contido.

> Conclusão da seção: os três ataques só deram certo por causa de **senha fraca + serviço sem controle de tentativas**. Resolver esses dois pontos já derruba a maior parte do risco demonstrado.
