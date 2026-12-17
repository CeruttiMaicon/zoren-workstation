# Solução de problemas

Sempre comece pelo log:

```bash
less ~/.zoren-workstation/logs/install.log
```

Cada módulo registra `[id] início` e `[id] fim: ok|failed|…`, e a saída de cada comando
vem logo abaixo. Use `--verbose` para ver a saída também no console.

## Docker: "funciona por partes, mas não de uma vez"

Era o `newgrp docker &&` do script antigo: ele abre um shell novo e **bloqueia** o script até
você digitar `exit`. O módulo atual usa `usermod -aG docker` e pede logout/login. Além disso:

- faz `apt-get install -y` (sem prompts);
- usa `systemctl is-active` em vez de `status` (que abre um pager);
- se o repositório do Docker ainda não tem o codename da sua versão do Ubuntu, usa o do último LTS (`noble`).

## "Agente SSH do 1Password não autenticou no GitHub"

1. 1Password → **Settings → Developer → Use the SSH agent**.
2. Mantenha o app **desbloqueado**.
3. Confirme: `SSH_AUTH_SOCK=~/.1password/agent.sock ssh-add -L` lista chaves?
4. `ssh -T git@github.com` responde "successfully authenticated"? A chave precisa estar cadastrada no GitHub.

Rode de novo só esse módulo: `./install.sh -m 1password-ssh`.

## Um módulo falhou, e agora?

Corrija a causa e rode só ele (`./install.sh -m cursor`). Módulos já instalados são
detectados e pulados; use `--force` para reinstalar.

## `curl | bash` não abre o menu

O menu lê o teclado de `/dev/tty`. Em ambientes sem terminal (CI, SSH sem `-t`) use o modo
não interativo: `--profile`/`--modules` com `--yes`.

## Distro não suportada

Suportadas: Ubuntu, Kubuntu, Linux Mint, Pop!_OS, Debian (família apt). Para outras, veja
a [camada de abstração](/dev/architecture#camada-de-sistema) — o caminho é implementar os `pkg_*`.
