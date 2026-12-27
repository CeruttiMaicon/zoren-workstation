# Testes

| Comando | O que faz | Onde roda |
|---|---|---|
| `tests/run.sh quality` | ShellCheck e shfmt | local, pre-push, `/test` |
| `tests/run.sh unit` | Bats e regressões | local, pre-push, `/test` |
| `tests/run.sh dry-run` | Simula todos os perfis | local, pre-push, `/test` |
| `tests/run.sh integration` | Instalação real em containers | local, `/test` |
| `tests/run.sh compatibility` | A mesma instalação real no Ubuntu LTS, no Ubuntu mais novo e no Debian estável | local |
| `tests/vm/run-vm.sh <distro>` | Instalação em máquina virtual com systemd | GitHub Actions (**Compatibilidade**) |

O pre-push é ativado com `scripts/setup-hooks.sh`.

## Compatibilidade

Os dois níveis gravam um relatório por módulo em `docs/compat/*.tsv`, e
`scripts/gen-compat-doc.sh` gera a [página de compatibilidade](/compatibilidade).

`tests/iso/run-iso.sh <kubuntu-lts|kubuntu|zorin|pop>` testa sobre o sistema da ISO oficial. Precisa de
`sudo` e de uns 25 GB livres.

O workflow **Compatibilidade** roda à mão, a cada release e no dia 2 de cada mês. Ele
não grava no repositório: baixe o artefato da execução, copie os `.tsv` para
`docs/compat/`, rode o gerador e faça o commit.

`distro` é `ubuntu-lts`, `ubuntu` ou `debian`. Para testar poucos módulos, use
`ZOREN_VM_MODULES=git,docker`.

## Testes de um módulo novo

1. Todo módulo precisa de `install_<id>` e `validate_<id>`; o teste de contrato cobra isso.
2. Se ele funciona sem tela, acrescente-o à lista `MODULES` de `tests/vm/run-vm.sh`.
3. Comportamento específico (ordem, distribuição, falha) ganha um caso em `tests/unit/regressions.sh`.
4. Instalações delicadas ganham um `tests/integration/<nome>.bats`, que roda em container.
