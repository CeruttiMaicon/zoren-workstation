# Publicar no GitHub Pages

O site (VitePress) **e** o `install.sh` são publicados juntos: no build, o `install.sh` é
copiado para `docs/public/`, então `https://seu-dominio/install.sh` serve sempre a versão
da branch `main`.

## 1. Repositório

```bash
git init && git add . && git commit -m "feat: zoren workstation"
gh repo create CeruttiMaicon/zoren-workstation --public --source=. --push
```

::: warning Atenção ao nome do repositório
O bootstrap baixa `https://codeload.github.com/<ZOREN_REPO>/tar.gz/<ZOREN_REF>`. Se o repositório
tiver outro nome/dono, ajuste `ZOREN_REPO` em `install.sh` (e `socialLinks`/`editLink` em
`docs/.vitepress/config.mts`). O repositório precisa ser **público** para o `curl` funcionar sem token.
:::

## 2. Ativar o Pages

No GitHub: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

O workflow `.github/workflows/pages.yml` já está pronto: a cada push em `main` ele roda os
testes, gera o site e publica.

::: tip Antes do domínio próprio
Sem domínio, o Pages publica em `https://<usuário>.github.io/zoren-workstation/` (um subcaminho),
e o VitePress precisa saber disso: `gh variable set DOCS_BASE --body /zoren-workstation/`.
Quando `get.zorensoftware.com` estiver no ar, apague: `gh variable delete DOCS_BASE`.
:::

## 3. Testar local

```bash
npm install
npm run docs:dev      # http://localhost:5173
npm run docs:build    # saída em docs/.vitepress/dist
npm test              # testes do instalador
```

## 4. Versionar releases

Tags (`v0.2.0`) permitem fixar uma versão:

```bash
curl -fsSL https://get.zorensoftware.com/install.sh | ZOREN_REF=v0.2.0 bash
```

Depois do domínio: veja [Domínio e curl](/deploy/domain).
