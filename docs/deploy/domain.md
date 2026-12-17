# Domínio e `curl | bash`

## Qual subdomínio?

`setup.zorensoftware.com` funciona, mas é genérico — e quando você tiver uma segunda
ferramenta, vai querer outro. Sugestões, da que mais recomendo para a menos:

| Subdomínio | Comando resultante | Por quê |
|---|---|---|
| **`get.zorensoftware.com`** ⭐ | `curl -fsSL get.zorensoftware.com/install.sh \| bash` | Convenção consagrada (`get.docker.com`, `get.pnpm.io`). Serve para todas as ferramentas futuras: `/workstation`, `/outra`. |
| `boot.zorensoftware.com` | `curl … boot.zorensoftware.com \| bash` | Curto e combina com "formatou, bootou, instalou". |
| `forge.zorensoftware.com` | | Combina com "forjar" o ambiente; mais marca, menos óbvio. |
| `new.zorensoftware.com` | | "PC novo". Curto, mas ambíguo. |

Este projeto usa **`get.zorensoftware.com`** (um único lugar para trocar:
`docs/.vitepress/config.mts`, `docs/public/CNAME`, `deploy/cloudflare-worker.js` e os comandos nos docs/README).

## 1. DNS (GitHub Pages)

No painel do DNS de `zorensoftware.com`:

| Tipo | Nome | Valor |
|---|---|---|
| `CNAME` | `get` | `ceruttimaicon.github.io` |

Depois, no GitHub: **Settings → Pages → Custom domain → `get.zorensoftware.com`** e marque
**Enforce HTTPS** (o certificado leva alguns minutos). O arquivo `docs/public/CNAME` já
mantém o domínio entre deploys.

Resultado: `https://get.zorensoftware.com/install.sh` ✅ e o site de documentação em `/`.

## 2. `curl -fsSL https://get.zorensoftware.com | bash` (sem `/install.sh`)

O GitHub Pages serve arquivos estáticos: a raiz `/` devolve o HTML do site, não o script.
Para o comando mais curto, coloque um **Cloudflare Worker** na frente que decide pelo
`User-Agent`:

- `curl`/`wget` → devolve o `install.sh`
- navegador → devolve o site normalmente

O código está pronto em `deploy/cloudflare-worker.js`:

1. Coloque o DNS do domínio (ou só do subdomínio) na Cloudflare, com o registro `get` *proxied* (nuvem laranja).
2. **Workers & Pages → Create → Worker** → cole `deploy/cloudflare-worker.js` → **Deploy**.
3. Em **Settings → Domains & Routes** adicione a rota `get.zorensoftware.com/*`.

Teste:

```bash
curl -fsSL https://get.zorensoftware.com | head -5     # mostra o script
```

::: tip Sem Cloudflare?
Use sempre `…/install.sh`. É o caminho oficial; o Worker é só conveniência.
:::

## Segurança

Quem roda `curl | bash` confia em você. Boas práticas já adotadas: HTTPS obrigatório,
script definido em funções (download parcial não executa), `--dry-run` para inspecionar,
e o comando `curl -fsSL URL | less` para ler antes. Considere publicar o checksum de cada release.
