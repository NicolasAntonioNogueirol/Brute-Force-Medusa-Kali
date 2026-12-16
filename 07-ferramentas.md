# 07 — Ferramentas de brute force (comparativo)

Comparativo que montei a partir das anotações do curso, para justificar a escolha do **Medusa** como ferramenta principal.

## Medusa ⭐ (escolhida)
- Nativa do Kali Linux.
- Brute force em vários protocolos: SSH, FTP, HTTP, SMB, Telnet e outros.
- Foco em **altíssima velocidade** e boa **escalabilidade** (paraleliza por threads e por hosts).
- Simples de usar — por isso foi a principal deste desafio.

## Hydra
- Suporta **50+ protocolos**, inclusive bancos de dados (SQL, MySQL, PostgreSQL).
- Baseada em rede; forte em ataques em **tempo real**.
- Usa wordlist para tentar várias senhas automaticamente.
- Menos indicada para ataques offline.

## Ncrack
- Desenvolvida pela equipe do **Nmap**.
- Identifica serviços ativos na rede; otimizada para **largura de banda**.
- Possui **modo stealth** (menos visível a sistemas de detecção), bom para grandes empresas.
- Fraqueza: não lida bem com páginas web complexas (HTML, tokens).

## John the Ripper
- Clássico de quebra de senha **offline** (quando já se tem o **hash**).
- Excelente para análise forense interna.
- Não ataca serviços em rede.

## WPScan
- Especializada em **WordPress**: vulnerabilidades conhecidas, plugins/temas desatualizados, enumeração de usuários e brute force no login do WP.
- Diferencial: base de dados de vulnerabilidades do WordPress.
- Limitação: só WordPress.

## Patator
- Modular e **altamente configurável**.
- Para usuários mais experientes que precisam de flexibilidade fina.

## Resumo da escolha
Para um laboratório que cobre **FTP + Web + SMB** com um fluxo único e didático, o **Medusa** entrega velocidade, suporte aos três protocolos e sintaxe simples — o melhor custo-benefício para o objetivo do desafio.
