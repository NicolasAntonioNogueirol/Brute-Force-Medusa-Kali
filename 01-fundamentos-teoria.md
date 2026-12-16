# 01 — Fundamentos: a teoria que embasou o desafio

Este documento reúne a base teórica que estudei **antes** do laboratório (graduação em ADS + módulos anteriores do bootcamp) e que foi aplicada diretamente neste desafio. A ideia é mostrar o caminho **vi → entendi → apliquei**.

## O que é um ataque de força bruta

Força bruta é o ato de tentar muitas combinações de senha até acertar. Historicamente ficou viável porque muita gente não usa senha forte (8+ dígitos com maiúsculas, minúsculas, números e caracteres especiais) e porque a computação paralela (GPUs com muitos núcleos/threads) gera milhões de combinações em pouco tempo. O efeito colateral de um ataque agressivo é até derrubar o serviço pelo volume de requisições.

## Tipos de ataque (como classifiquei nas anotações)

- **Dicionário:** usa uma lista pré-pronta das senhas/combinações mais comuns (amplamente disponíveis online). Rápido quando a senha é previsível.
- **Força bruta pura:** testa **todas** as combinações possíveis (bilhões/trilhões). Só é prático contra senhas curtas/simples.
- **Híbrido:** combina wordlist + força bruta num só algoritmo. Se eu alimentar a lista com dados reais do alvo (via **OSINT**), a taxa de acerto sobe bastante.
- **Password Spraying:** inverte a lógica — poucas senhas comuns testadas contra **muitos** usuários, para **não** estourar o bloqueio por conta. Mais estratégico e silencioso.
- **Credential Stuffing:** reusa credenciais **já vazadas** em outros serviços.

## Metodologia de pentest (PTES) e onde o brute force entra

Na metodologia que estudei, o ataque não começa pela senha — começa pela **enumeração**. A fase de **exploração** do PTES é onde se validam as vulnerabilidades, e é ali que entram as técnicas de quebra de senha de serviços como **SSH, SMTP e FTP**. Por isso, em todos os cenários deste desafio eu primeiro **enumero** (Nmap / enum4linux) e só depois ataco.

Fluxo que segui: **Reconhecimento/OSINT → Enumeração → Exploração (brute force) → Validação de acesso → Recomendações (mitigação).**

## OSINT

OSINT (Open Source Intelligence) é a coleta de informação em fontes abertas. No contexto de brute force, OSINT alimenta o ataque **híbrido**: nomes, datas, termos da empresa viram candidatos de senha. Ferramenta de apoio ao raciocínio: o [OSINT Framework](https://osintframework.com/).

## Camadas de defesa (base da seção de mitigação)

- **MFA** (segundo fator) — mesmo com a senha certa, o acesso não se completa.
- **CAPTCHA** — quebra a automação de scripts.
- **Autenticação federada / SSO** (login com Google e outros provedores) — dificulta o brute force direto; nesses casos o ataque migra para malware/engenharia social.
- **Account lockout / rate limiting** — limita tentativas por conta e por IP.

> Ligação direta com o laboratório: cada vulnerabilidade que explorei nos cenários 1–3 é neutralizada por uma ou mais dessas camadas (ver `06-mitigacoes.md`).
