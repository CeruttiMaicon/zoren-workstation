# Começando

## Requisitos

- Ubuntu, Kubuntu, Linux Mint, Pop!_OS ou Debian (família apt)
- Usuário comum com `sudo` — **não rode como root**
- Internet e `curl` ou `wget`. O Ubuntu recém-instalado costuma não trazer o `curl`: instale com `sudo apt install curl` ou use o `wget`

## Instalar

::: code-group

```bash [curl]
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
```

```bash [wget]
wget -qO- https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
```

```bash [process substitution]
bash <(curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh)
```

```bash [a partir do repositório]
git clone https://github.com/CeruttiMaicon/zoren-workstation.git
cd zoren-workstation
./install.sh
```

:::

Para passar opções quando usa `curl | bash`, use `bash -s --`:

```bash
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash -s -- --profile laravel --dry-run
```

## O que acontece

1. O script baixa o projeto completo para `~/.zoren-workstation/src` e se reexecuta de lá.
2. Detecta a distro e instala o `whiptail` se faltar.
3. **Menu de perfil** → **checklist de componentes** → dependências adicionadas automaticamente.
4. **Resumo** e confirmação ("Deseja continuar?").
5. Instala módulo por módulo; cada um é validado depois.
6. **Relatório final** com ✓/✗, tempo e passos manuais pendentes.

```
======================================
Resumo da Instalação
======================================

✓ Docker                 1m 12s
✓ PHP                    18s
✓ Composer               4s
✗ Cursor                 validação falhou

Log completo:
  ~/.zoren-workstation/logs/install.log
```

## Depois da instalação

Alguns módulos deixam passos que só você pode fazer (logout para o grupo `docker`,
`sudo tailscale up`, ativar o agente SSH do 1Password…). Eles aparecem em
**"Próximos passos manuais"** no fim do relatório.

## Onde ficam as coisas

| Caminho | O que é |
|---|---|
| `~/.zoren-workstation/logs/install.log` | Log completo de todas as execuções |
| `~/.zoren-workstation/src` | Cópia do projeto baixada pelo bootstrap |
| `~/.zoren-workstation/shell.d/*.sh` | Snippets de shell dos módulos (PATH, aliases, init) |
| `~/.zoren-workstation/config.env` | Suas variáveis (opcional), ex.: `ZOREN_NODE_VERSION=24.0.0` |
