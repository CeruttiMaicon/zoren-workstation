# Linha de comando

```
install.sh [opções]
```

| Opção | Descrição |
|---|---|
| `-n`, `--dry-run` | Mostra o que seria feito, sem executar |
| `-p`, `--profile <id>` | Usa um perfil sem abrir o menu |
| `-m`, `--modules <a,b,c>` | Instala módulos específicos (dependências entram sozinhas) |
| `-x`, `--exclude <a,b>` | Remove módulos da seleção |
| `-y`, `--yes` | Não pergunta nada — modo silencioso para automação |
| `--no-ui` | Perguntas em texto puro (sem Whiptail) |
| `-f`, `--force` | Reinstala mesmo que já esteja instalado |
| `-v`, `--verbose` | Mostra a saída dos comandos no console (além do log) |
| `-l`, `--list` | Lista módulos |
| `--list-profiles` | Lista perfis |
| `--log-file <arquivo>` | Log em outro lugar |
| `-V`, `--version` / `-h`, `--help` | |

## Variáveis de ambiente

| Variável | Padrão | Efeito |
|---|---|---|
| `ZOREN_REPO` | `CeruttiMaicon/zoren-workstation` | Repositório usado pelo bootstrap |
| `ZOREN_REF` | `main` | Branch ou tag baixada pelo bootstrap |
| `ZOREN_NODE_VERSION` | `26.15.0` | Versão do Node instalada via nvm |
| `ZOREN_PHP_VERSION` | *(da distro)* | Ex.: `8.4` → usa o PPA ondrej/php (Ubuntu) |
| `ZOREN_PROJECTS_DIR` | `~/Projects` | Onde o módulo `zshmap` clona |
| `ZOREN_GIT_NAME`, `ZOREN_GIT_EMAIL` | — | Usados pelo `git-signing` sem perguntar |
| `ZOREN_CURSOR_DEB_URL` | endpoint oficial | Se o link do .deb do Cursor mudar |
| `NO_COLOR` | — | Desliga cores |

Você pode guardá-las em `~/.zoren-workstation/config.env` (é um arquivo `KEY=valor` carregado no início).

## Exemplos

```bash
# Tudo automático para um servidor de dev
./install.sh -y -m docker,node,zsh,starship

# Perfil Laravel, mas sem Bun
./install.sh --profile laravel --exclude bun

# Simular o perfil completo
./install.sh --dry-run --profile zoren-full
```

O código de saída é `0` se tudo deu certo e `1` se algum módulo falhou (útil em automações).
