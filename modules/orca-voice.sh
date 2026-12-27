#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo orca-voice — baixa o modelo de ditado do Orca e deixa a voz ativada.
# Item opcional: nenhum outro módulo depende dele.
# Versões e hashes iguais aos do catálogo do próprio Orca.

module_register orca-voice label="Orca: voz (Whisper, 890MB)" category="Editores" parent="orca" deps="orca" \
  desc="Modelo de ditado Whisper Large v3 Turbo, em português (opcional)"

ORCA_DIR="$HOME/.config/orca"
ORCA_VOICE_MODEL="$ORCA_DIR/speech-models/whisper-large-v3-turbo/whisper-large-v3-turbo-Q8_0.gguf"

# orca_model <arquivo> <repositório> <revisão> <sha256>
orca_model() {
  local file=$1 url="https://huggingface.co/$2/resolve/$3/${1##*/}?download=true"
  [[ -f "$file" ]] && sha256sum --status -c <<<"$4  $file" && return 0
  ensure_dir "${file%/*}"
  download "$url" "$file.part" || return 1
  is_dry && return 0
  if ! sha256sum --status -c <<<"$4  $file.part"; then
    rm -f "$file.part"
    log_error "Modelo corrompido ou alterado: ${file##*/}"
    return 1
  fi
  mv "$file.part" "$file"
}

# O Orca importa este arquivo na primeira abertura. Depois que ele já tem
# banco de configurações, não há como ativar por fora.
orca_enable_voice() {
  if [[ -e "$ORCA_DIR/profiles/local-default/profile-state.db" || -e "$ORCA_DIR/orca-data.json" ]]; then
    add_note "Orca: ative a voz em Configurações → Voz (modelo Whisper Large v3 Turbo)."
    return 0
  fi
  ensure_dir "$ORCA_DIR"
  write_user_file "$ORCA_DIR/orca-data.json" <<'EOF'
{"settings":{"voice":{"enabled":true,"sttModel":"whisper-large-v3-turbo","dictationLanguage":"pt","dictationMode":"toggle","dictationHoldToRecord":false},"voiceDictationModeDefaultedToAuto":true}}
EOF
}

installed_orca_voice() { [[ -f "$ORCA_VOICE_MODEL" ]]; }

install_orca_voice() {
  orca_model "$ORCA_DIR/speech-models/silero-vad-v6.2/silero-vad-v6.2-F32.gguf" \
    handy-computer/silero-vad-v6.2-gguf 97bbd75179f535e4708bccdf61e9278b8b60dfc7 \
    0d871a800c420fdd5d1b17a3aea4296d1c39608f0ff4a9295eb76457eb1c88e6
  orca_model "$ORCA_VOICE_MODEL" \
    handy-computer/whisper-large-v3-turbo-gguf 5eaf945c7978e564bae5b28a5b1639dd93c2bfb1 \
    b2e30cc286bc9f3aba4db9099fc7403543497c05ce7100d0d83091ddfd25a183
  orca_enable_voice
}

validate_orca_voice() { installed_orca_voice; }
