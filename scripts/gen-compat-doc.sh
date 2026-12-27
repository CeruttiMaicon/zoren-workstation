#!/usr/bin/env bash
# Gera docs/compatibilidade.md a partir dos relatórios em docs/compat/*.tsv.
# Só aparece como testado o que tem uma linha de resultado.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/docs/compatibilidade.md"
shopt -s nullglob
reports=("$ROOT"/docs/compat/*.tsv)

# Um módulo pode ser coberto por mais de um teste: vira uma linha só, que falha
# se qualquer um deles falhar.
merged="$(mktemp)"
trap 'rm -f "$merged"' EXIT
if ((${#reports[@]})); then
  awk -F'\t' -v OFS='\t' 'FNR > 1 {
    key = $1 SUBSEP $2 SUBSEP $3 SUBSEP $4 SUBSEP $5
    if (!(key in row) || $6 != "passou") { row[key] = $0 }
    if ($6 != "passou") failed[key] = 1
    else if (failed[key]) next
  }
  END { for (key in row) print row[key] }' "${reports[@]}" >"$merged"
fi

{
  cat <<'MD'
# Compatibilidade

Gerado por `scripts/gen-compat-doc.sh` a partir das execuções reais dos testes. O que não aparece aqui não foi executado.

- **container**: módulos de terminal em um container descartável (`tests/matrix.sh`).
- **vm**: máquina virtual com systemd, a partir da imagem oficial da distribuição (`tests/vm/run-vm.sh`).
- Logins, dock, atalhos e KDE precisam de tela e **não são testados**.

## Resumo

| Distribuição | Versão | Nível | Passaram | Falharam | Data | Projeto |
|---|---|---|---|---|---|---|
MD
  if ((${#reports[@]})); then
    awk -F'\t' '{
      key = $1 " | " $2 " | " $4
      if ($6 == "passou") ok[key]++; else bad[key]++
      date[key] = $7; version[key] = $8
    }
    END { for (k in date) printf "| %s | %d | %d | %s | %s |\n", k, ok[k], bad[k], date[k], version[k] }' \
      "$merged" | sort
  fi
  cat <<'MD'
| Kubuntu | não testado | | | | | |
| Zorin OS | não testado | | | | | |
| Pop!_OS | não testado | | | | | |

Kubuntu, Zorin OS e Pop!_OS são alvos do projeto, mas não têm imagem oficial para os testes automáticos.

## Detalhes

| Distribuição | Versão | Arquitetura | Nível | Módulo | Resultado | Erro |
|---|---|---|---|---|---|---|
MD
  if ((${#reports[@]})); then
    awk -F'\t' '{
      gsub(/\|/, "\\|", $9)
      printf "| %s | %s | %s | %s | %s | %s | %s |\n", $1, $2, $3, $4, $5, ($6 == "passou" ? "✅ passou" : "❌ falhou"), $9
    }' "$merged" | sort
  fi
} >"$OUT"
echo "Gerado: $OUT"
