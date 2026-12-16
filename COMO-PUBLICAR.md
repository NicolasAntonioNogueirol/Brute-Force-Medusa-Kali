# Como publicar este repositório no GitHub

> Arquivo auxiliar — pode apagar depois de publicar. O relatório em si é o `README.md`.

## 1. Criar o repositório no GitHub
No site do GitHub: **New repository** → nome sugerido `brute-force-medusa-kali` → marque **Public** → **Create repository**. Não adicione README/.gitignore pelo site (já estão aqui).

## 2. Enviar os arquivos (pela pasta do projeto)
```bash
cd brute-force-medusa-kali

git init
git add .
git commit -m "Desafio de Projeto 1 - Brute Force com Medusa e Kali Linux"
git branch -M main
git remote add origin https://github.com/NicolasAntonioNogueirol/brute-force-medusa-kali.git
git push -u origin main
```

## 3. Antes de entregar na DIO
- [ ] Adicionar seus **prints reais** em `images/` (ver `images/README.md`).
- [ ] Preencher os campos `<PREENCHER_COM_SEU_PRINT>` e `________` no `README.md` e nos `docs/`.
- [ ] Conferir se o repositório está **público**.
- [ ] Copiar o link do repositório e usar o botão **"Entregar Projeto"** na plataforma.

## 4. (Opcional) tornar os scripts executáveis
```bash
chmod +x scripts/*.sh
```
