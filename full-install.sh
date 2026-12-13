#!/usr/bin/env bash
# VGM FULL INSTALL — banner de login + prompt a juego en una sola pasada.
# Uso: curl ... | sudo bash -s -- [--theme csl|vanguard] [--no-banner] [--no-prompt]
set -euo pipefail

BANNER_RAW="https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-login-banner/main/install.sh"
PROMPT_RAW="https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/omb/install.sh"
THEME=csl
DO_BANNER=1
DO_PROMPT=1

for arg in "$@"; do
    case "$arg" in
        --theme) ;;
        --theme=*) THEME="${arg#*=}" ;;
        --no-banner) DO_BANNER=0 ;;
        --no-prompt) DO_PROMPT=0 ;;
        -h|--help)
            echo "Uso: full-install.sh [--theme csl|vanguard] [--no-banner] [--no-prompt]"
            exit 0 ;;
        csl|vanguard) THEME="$arg" ;;
        *) ;;
    esac
done

say(){ printf "\033[1;36m==>\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

say "VGM FULL INSTALL — tema $THEME"

if [ "$DO_BANNER" = "1" ]; then
    say "1/2 Banner de login"
    if [ "$(id -u)" -eq 0 ]; then
        curl -fsSL "$BANNER_RAW" | bash -s -- --purge --system --theme "$THEME"
    else
        curl -fsSL "$BANNER_RAW" | sudo bash -s -- --purge --system --theme "$THEME"
    fi
else
    warn "Banner omitido (--no-banner)"
fi

if [ "$DO_PROMPT" = "1" ]; then
    say "2/2 Prompt (Oh My Bash)"
    target="${SUDO_USER:-$USER}"
    if [ -n "${SUDO_USER:-}" ]; then
        home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
    else
        home="$HOME"
    fi
    if [ -n "${OSH:-}" ] && [ -f "${OSH}/oh-my-bash.sh" ]; then
        omb_dir="$OSH"
    else
        omb_dir="$home/.oh-my-bash"
    fi
    if [ ! -f "$omb_dir/oh-my-bash.sh" ]; then
        warn "Oh My Bash no está instalado para $target en $omb_dir; se omite el prompt."
        warn "Instálelo desde https://github.com/ohmybash/oh-my-bash y repita con --no-banner"
    elif [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
        su - "$SUDO_USER" -c "export OSH='$omb_dir'; curl -fsSL '$PROMPT_RAW' | bash"
    else
        export OSH="$omb_dir"
        curl -fsSL "$PROMPT_RAW" | bash
    fi
else
    warn "Prompt omitido (--no-prompt)"
fi

say "Validación"
if [ -x /usr/local/bin/vgm-login ]; then
    /usr/local/bin/vgm-login >/dev/null 2>&1 || true
    say "banner instalado en /usr/local/bin/vgm-login"
else
    warn "no encontré /usr/local/bin/vgm-login"
fi

say "Listo. Abra una terminal nueva."
