# Compatibilidade

Gerado por `scripts/gen-compat-doc.sh` a partir das execuções reais dos testes. O que não aparece aqui não foi executado.

- **container**: módulos de terminal em um container descartável (`tests/matrix.sh`).
- **vm**: máquina virtual com systemd, a partir da imagem oficial da distribuição (`tests/vm/run-vm.sh`).
- Logins, dock, atalhos e KDE precisam de tela e **não são testados**.

## Resumo

| Distribuição | Versão | Nível | Passaram | Falharam | Data | Projeto |
|---|---|---|---|---|---|---|
| Debian | 13 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.04 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.10 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Kubuntu | não testado | | | | | |
| Zorin OS | não testado | | | | | |
| Pop!_OS | não testado | | | | | |

Kubuntu, Zorin OS e Pop!_OS são alvos do projeto, mas não têm imagem oficial para os testes automáticos.

## Detalhes

| Distribuição | Versão | Arquitetura | Nível | Módulo | Resultado | Erro |
|---|---|---|---|---|---|---|
| Debian | 13 | amd64 | container | bun | ✅ passou |  |
| Debian | 13 | amd64 | container | composer | ✅ passou |  |
| Debian | 13 | amd64 | container | docker | ✅ passou |  |
| Debian | 13 | amd64 | container | eza | ✅ passou |  |
| Debian | 13 | amd64 | container | git | ✅ passou |  |
| Debian | 13 | amd64 | container | node | ✅ passou |  |
| Debian | 13 | amd64 | container | nvm | ✅ passou |  |
| Debian | 13 | amd64 | container | php | ✅ passou |  |
| Debian | 13 | amd64 | container | pnpm | ✅ passou |  |
| Debian | 13 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Debian | 13 | amd64 | container | starship | ✅ passou |  |
| Debian | 13 | amd64 | container | zsh | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | bun | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | composer | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | docker | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | eza | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | git | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | node | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | nvm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | php | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | pnpm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | starship | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | zsh | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | bun | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | composer | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | docker | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | eza | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | git | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | node | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | nvm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | php | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | pnpm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | starship | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | zsh | ✅ passou |  |
