#!/usr/bin/env bash
# VGM TRON para Oh My Bash — instalador
set -euo pipefail

RAW="https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/omb"
THEME=vgm-tron
ACTION=install
DRY=0

for arg in "$@"; do
    case "$arg" in
        --uninstall) ACTION=uninstall ;;
        --dry-run) DRY=1 ;;
        -h|--help) echo "Uso: install.sh [--uninstall] [--dry-run]"; exit 0 ;;
        *) echo "Opción desconocida: $arg" >&2; exit 1 ;;
    esac
done

OMB_DIR="${OSH:-$HOME/.oh-my-bash}"
THEME_DIR="$OMB_DIR/themes/$THEME"
BASHRC="$HOME/.bashrc"
STATE_DIR="$HOME/.config/vgm-tron"

say(){ printf "\033[1;36m==>\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

if [ ! -f "$OMB_DIR/oh-my-bash.sh" ]; then
    warn "No encontré Oh My Bash en $OMB_DIR"
    echo "    Instálelo primero: https://github.com/ohmybash/oh-my-bash"
    exit 1
fi

if [ "$ACTION" = "uninstall" ]; then
    say "Quitando tema $THEME"
    prev=""
    [ -f "$STATE_DIR/previous-theme" ] && prev="$(cat "$STATE_DIR/previous-theme")"
    if [ -n "$prev" ]; then
        sed -i "s/^[[:space:]]*OSH_THEME=.*/OSH_THEME="$prev"/" "$BASHRC" 2>/dev/null || true
        say "OSH_THEME restaurado a $prev"
    fi
    [ "$DRY" = "1" ] || rm -rf "$THEME_DIR"
    say "Listo. Abra una terminal nueva."
    exit 0
fi

say "Instalando tema $THEME en $THEME_DIR"
if [ "$DRY" = "1" ]; then
    echo "  [dry-run] copiaría el tema y pondría OSH_THEME=$THEME en $BASHRC"
    exit 0
fi

mkdir -p "$THEME_DIR" "$STATE_DIR"
if [ -f "$(dirname "${BASH_SOURCE[0]:-$0}")/$THEME.theme.sh" ] 2>/dev/null; then
    cp "$(dirname "${BASH_SOURCE[0]:-$0}")/$THEME.theme.sh" "$THEME_DIR/"
else
    curl -fsSL "$RAW/$THEME.theme.sh" -o "$THEME_DIR/$THEME.theme.sh"
fi

if [ ! -f "$STATE_DIR/previous-theme" ]; then
    cur=$(grep -m1 -E '^[[:space:]]*OSH_THEME=' "$BASHRC" 2>/dev/null | cut -d= -f2- | tr -d '"'"'"'\r' || true)
    printf '%s' "${cur:-font}" > "$STATE_DIR/previous-theme"
fi

cp -a "$BASHRC" "$BASHRC.bak-$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true
if grep -qE '^[[:space:]]*OSH_THEME=' "$BASHRC" 2>/dev/null; then
    sed -i "s/^[[:space:]]*OSH_THEME=.*/OSH_THEME="$THEME"/" "$BASHRC"
else
    printf '\nOSH_THEME="%s"\n' "$THEME" >> "$BASHRC"
fi

say "Listo. Abra una terminal nueva o ejecute: exec bash -l"
