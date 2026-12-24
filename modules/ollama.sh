#!/usr/bin/env bash
# shellcheck shell=bash
# Ollama e modelos locais. Cada modelo é um item separado no checklist.

module_register ollama label="Ollama" category="IA" deps="base" cmd="ollama" \
  desc="Modelos de IA locais (instalador oficial)"

install_ollama() {
  pkg_install zstd
  run_sh "curl -fsSL https://ollama.com/install.sh | sh"
}
validate_ollama() { command_exists ollama; }

# ollama_has <modelo> — sem "grep -q", que quebra o pipe com pipefail.
ollama_has() {
  command_exists ollama &&
    ollama list 2>/dev/null | awk -v m="$1" '$1 == m || $1 == m ":latest" { found = 1 } END { exit !found }'
}

# free_gb → espaço livre onde os modelos são gravados.
free_gb() {
  local dir=/usr/share/ollama
  [[ -d "$dir" ]] || dir=/
  df -BG --output=avail "$dir" | tail -1 | tr -dc '0-9'
}

# ollama_pull <modelo> <tamanho em GB>
ollama_pull() {
  local free
  if ! is_dry; then
    free="$(free_gb)"
    if ((free < $2 + 3)); then
      add_note "Ollama: sem espaço para $1 (${2}GB; livres ${free}GB). Depois: ollama pull $1"
      return "$RC_NOT_APPLICABLE"
    fi
    # O serviço demora um pouco para responder logo após a instalação.
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      ollama list >/dev/null 2>&1 && break
      sleep 2
    done
  fi
  run ollama pull "$1"
}

module_register ollama-qwen35 label="Modelo qwen3.5:27b (17GB)" category="IA" deps="ollama" parent="ollama" \
  desc="Modelo padrão, uso geral"
installed_ollama_qwen35() { ollama_has qwen3.5:27b; }
install_ollama_qwen35()   { ollama_pull qwen3.5:27b 17; }
validate_ollama_qwen35()  { ollama_has qwen3.5:27b; }

module_register ollama-qwen3 label="Modelo qwen3:8b (5GB)" category="IA" deps="ollama" parent="ollama" \
  desc="Modelo menor e mais leve (opcional)"
installed_ollama_qwen3() { ollama_has qwen3:8b; }
install_ollama_qwen3()   { ollama_pull qwen3:8b 6; }
validate_ollama_qwen3()  { ollama_has qwen3:8b; }

module_register ollama-bge-m3 label="Modelo bge-m3 (1GB)" category="IA" deps="ollama" parent="ollama" \
  desc="Embeddings para busca semântica (opcional)"
installed_ollama_bge_m3() { ollama_has bge-m3; }
install_ollama_bge_m3()   { ollama_pull bge-m3 2; }
validate_ollama_bge_m3()  { ollama_has bge-m3; }

module_register ollama-coder label="Modelo qwen3-coder:30b (18GB)" category="IA" deps="ollama" parent="ollama" \
  desc="Modelo para programação (opcional)"
installed_ollama_coder() { ollama_has qwen3-coder:30b; }
install_ollama_coder()   { ollama_pull qwen3-coder:30b 18; }
validate_ollama_coder()  { ollama_has qwen3-coder:30b; }
