# Dry-run

```bash
./install.sh --dry-run --profile laravel
```

Mostra **exatamente** o que seria executado — comandos, arquivos que seriam escritos,
repositórios que seriam adicionados — sem alterar a máquina.

```
▶ Docker
  [dry-run] sudo apt-get remove -y docker.io
  [dry-run] sudo install -m 0755 -d /etc/apt/keyrings
  [dry-run] escrever (root) /etc/apt/sources.list.d/docker.sources
  [dry-run] sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y docker-ce ...
```

## Como funciona

Todo efeito colateral dos módulos passa por helpers (`run`, `run_sh`, `run_sudo`,
`write_root_file`, `write_user_file`, `shell_snippet`, `git_clone_or_update`…). Em
`--dry-run` eles apenas imprimem. Por isso **qualquer módulo novo ganha dry-run de graça**,
desde que use os helpers.

## O que o dry-run *executa*

Somente leituras: detectar a distro, checar o que **já está instalado** (então ele não lista
o que você já tem) e resolver dependências. Nada de `sudo`, rede de instalação ou escrita.

::: warning Limitação
Como nada é instalado, comandos que dependem do resultado de passos anteriores
(ex.: a lista de chaves do agente SSH) aparecem com valores de exemplo (`<chave-do-1password>`).
:::
