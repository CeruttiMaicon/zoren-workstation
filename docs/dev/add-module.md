# Criar um módulo

Um módulo é **um arquivo em `modules/`**. Não há nada para registrar em outro lugar: o
instalador carrega `modules/*.sh` sozinho, e o módulo aparece no menu, em `--list` e no
[catálogo](/modules/).

## 1. O arquivo

`modules/lazygit.sh`:

```bash
#!/usr/bin/env bash
# shellcheck shell=bash

# Metadados (executado ao carregar — não faça mais nada no topo do arquivo)
module_register lazygit \
  label="lazygit" category="Dev" deps="base" cmd="lazygit" \
  desc="TUI para git"

# Obrigatória: instala. Use SEMPRE os helpers (veja abaixo).
install_lazygit() {
  pkg_install lazygit
}

# Obrigatória: confere se deu certo. Retorno ≠ 0 = módulo falhou.
validate_lazygit() {
  lazygit --version >/dev/null
}
```

Pronto. `./install.sh --dry-run -m lazygit` já funciona.

## 2. O contrato

| Função | Obrigatória | Papel |
|---|---|---|
| `module_register <id> …` | sim | metadados |
| `install_<id>` | sim | instala; `return 10` = "não se aplica" (não é falha) |
| `validate_<id>` | sim | valida depois do install |
| `installed_<id>` | não | "já instalado?" Se omitida, usa `cmd=` com `command -v` |

IDs com hífen viram underscore nas funções: `git-signing` → `install_git_signing`.

Campos de `module_register`: `label`, `category`, `deps` (separados por espaço), `cmd`,
`desc`, `hidden=1` (some do checklist).

## 3. Helpers — a regra de ouro

Use sempre os helpers para tudo que altera o sistema, senão o `--dry-run` deixa de ser confiável:

| Quero… | Use |
|---|---|
| instalar pacotes apt | `pkg_install a b` |
| adicionar repositório de terceiros | `pkg_add_repo nome <url-chave> "deb [signed-by=@KEYRING@] …"` |
| instalar um `.deb` da web | `install_deb_from_url <url> nome.deb` |
| rodar um comando | `run cmd args…` / `run_sudo cmd args…` |
| rodar um pipe (`curl … \| sh`) | `run_sh "curl … \| $SUDO sh"` |
| escrever arquivo | `write_user_file` / `write_root_file` (conteúdo via stdin) |
| PATH, aliases, init de shell | `shell_snippet nome <<'EOF' … EOF` |
| clonar repo | `git_clone_or_update destino url [fallback]` |
| mesclar JSON (settings) | `json_merge arquivo '{"chave":"valor"}'` |
| deixar um aviso para o fim | `add_note "faça logout/login"` |
| perguntar algo | `ui_input`, `ui_yesno`, `ui_pause` (respeitam `--yes`) |
| ramificar por distro | `$DISTRO_BASE`, `$DISTRO_CODENAME`, `is_kde`, `require_arch amd64` |
| algo só quando não é dry-run | `is_dry` |

## 4. Boas práticas

- **Idempotência**: rodar duas vezes não pode quebrar nada. Não sobrescreva arquivos do usuário.
- **Sem `newgrp`, `exec`, pagers (`systemctl status`) ou prompts sem `-y`** — travam a automação.
- **Falhe cedo e claro**: `log_error "o que houve"; return 1`. Cada módulo roda com `set -e`.
- **Não defina efeitos no topo do arquivo**; só `module_register` e funções.
- Confira com `shellcheck` e `tests/run.sh` (ele valida o contrato de todos os módulos).

## 5. Colocar em um perfil

Adicione o id em `PROFILE_MODULES` de `profiles/*.conf`.
