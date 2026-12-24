#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos fonts (JetBrains Mono Nerd Font) e firacode.
#
# Instala SOMENTE as duas variantes usadas:
#   JetBrainsMonoNerdFontMono-Regular.ttf  → terminal (Konsole/ZSH/Starship)
#   JetBrainsMonoNerdFont-Regular.ttf      → editor (VS Code/Cursor)

module_register fonts label="Fontes (JetBrainsMono Nerd Font)" category="Aparência" deps="base" \
  desc="Nerd Font para terminal (Mono) e editores; configura VS Code/Cursor"

FONT_URL="${ZOREN_FONT_URL:-https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip}"
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
FONT_FILES=(JetBrainsMonoNerdFontMono-Regular.ttf JetBrainsMonoNerdFont-Regular.ttf)

installed_fonts() {
  local f
  for f in "${FONT_FILES[@]}"; do [[ -f "$FONT_DIR/$f" ]] || return 1; done
}

install_fonts() {
  ensure_dir "$FONT_DIR"
  if is_dry; then
    log_dry "baixar $FONT_URL e extrair ${FONT_FILES[*]} em $FONT_DIR"
  else
    local tmp; tmp="$(mktemp -d "$RUN_DIR/fonts.XXXXXX")"
    download "$FONT_URL" "$tmp/font.zip"
    # -j: ignora diretórios internos; lista explícita = só estas fontes.
    unzip -o -j -q "$tmp/font.zip" "${FONT_FILES[@]}" -d "$FONT_DIR"
  fi
  run fc-cache -f "$FONT_DIR"

  # Editores usam a variante proporcional-ao-código (não-Mono).
  local editor_patch='{"editor.fontFamily":"JetBrainsMono Nerd Font, monospace","terminal.integrated.fontFamily":"JetBrainsMono Nerd Font Mono"}'
  json_merge "$HOME/.config/Code/User/settings.json"   "$editor_patch"
  json_merge "$HOME/.config/Cursor/User/settings.json" "$editor_patch"
}

validate_fonts() {
  installed_fonts && fc-list | grep -i "JetBrainsMono Nerd Font Mono" >/dev/null
}

# --- firacode --------------------------------------------------------------
module_register firacode label="Fira Code" category="Aparência" deps="base" \
  desc="Fonte Fira Code (pacote da distro)"

installed_firacode() { pkg_is_installed fonts-firacode; }
install_firacode()   { pkg_install fonts-firacode; }
validate_firacode()  { fc-list | grep -i "Fira Code" >/dev/null; }
