#!/usr/bin/env bash
# VGM PROMPT — instalador
# https://github.com/VANGUARDMONITOR/vgm-prompt
set -euo pipefail

RAW="https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main"
MODE=user
ACTION=install
DRY=0

MARK_BEGIN="# >>> vgm-prompt >>>"
MARK_END="# <<< vgm-prompt <<<"

usage() {
    cat <<'EOT'
VGM PROMPT — tema cyberpunk para bash

Uso:
  install.sh [--user|--system] [--uninstall] [--dry-run]

  --user        Instala para el usuario actual (por defecto)
  --system      Instala para todos los usuarios (requiere sudo)
  --uninstall   Quita el tema
  --dry-run     Muestra lo que haría, sin cambiar nada
EOT
}

for arg in "$@"; do
    case "$arg" in
        --user) MODE=user ;;
        --system) MODE=system ;;
        --uninstall) ACTION=uninstall ;;
        --dry-run) DRY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Opción desconocida: $arg" >&2; exit 1 ;;
    esac
done

SUDO=""
if [ "$MODE" = "system" ] && [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
fi

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"

if [ "$MODE" = "system" ]; then
    DATA_DIR="/usr/local/share/vgm-prompt"
    HOOK="/etc/profile.d/vgm-prompt.sh"
else
    DATA_DIR="$HOME/.local/share/vgm-prompt"
    HOOK="$HOME/.bashrc"
fi

fetch_prompt() {
    local dest="$1"
    if [ -n "$SRC_DIR" ] && [ -f "$SRC_DIR/prompt.sh" ]; then
        echo "==> Usando prompt.sh local"
        $SUDO install -Dm644 "$SRC_DIR/prompt.sh" "$dest"
    else
        echo "==> Descargando prompt.sh"
        if [ -n "$SUDO" ]; then
            $SUDO mkdir -p "$(dirname "$dest")"
            curl -fsSL "$RAW/prompt.sh" | $SUDO tee "$dest" >/dev/null
            $SUDO chmod 644 "$dest"
        else
            mkdir -p "$(dirname "$dest")"
            curl -fsSL "$RAW/prompt.sh" -o "$dest"
            chmod 644 "$dest"
        fi
    fi
}

strip_block() {
    local file="$1"
    [ -f "$file" ] || return 0
    if grep -qF "$MARK_BEGIN" "$file" 2>/dev/null; then
        if [ "$DRY" = "1" ]; then
            echo "==> [dry-run] quitaría el bloque de $file"
            return 0
        fi
        local tmp
        tmp="$(mktemp)"
        awk -v b="$MARK_BEGIN" -v e="$MARK_END" '
            index($0,b){skip=1;next}
            index($0,e){skip=0;next}
            !skip{print}
        ' "$file" > "$tmp"
        if [ -n "$SUDO" ]; then
            $SUDO cp "$tmp" "$file"
        else
            cp "$tmp" "$file"
        fi
        rm -f "$tmp"
    fi
}

if [ "$ACTION" = "uninstall" ]; then
    echo "==> Quitando VGM PROMPT ($MODE)"
    strip_block "$HOOK"
    if [ "$DRY" != "1" ]; then
        if [ -n "$SUDO" ]; then
            $SUDO rm -rf "$DATA_DIR"
            $SUDO rm -f "$HOOK.vgm" 2>/dev/null || true
        else
            rm -rf "$DATA_DIR"
        fi
        if [ "$MODE" = "system" ]; then
            $SUDO rm -f "$HOOK"
        fi
    fi
    echo "==> Listo. Abra una terminal nueva."
    exit 0
fi

echo "==> Instalando VGM PROMPT ($MODE)"
if [ "$DRY" = "1" ]; then
    echo "==> [dry-run] destino: $DATA_DIR/prompt.sh"
    echo "==> [dry-run] bloque en: $HOOK"
    exit 0
fi

fetch_prompt "$DATA_DIR/prompt.sh"

if [ "$MODE" = "system" ]; then
    BLOCK="$MARK_BEGIN
[ -f $DATA_DIR/prompt.sh ] && . $DATA_DIR/prompt.sh
$MARK_END"
    if [ "$DRY" != "1" ]; then
        printf '%s
' "$BLOCK" | $SUDO tee "$HOOK" >/dev/null
        $SUDO chmod 644 "$HOOK"
    fi
else
    strip_block "$HOOK"
    {
        printf '
%s
' "$MARK_BEGIN"
        printf '[ -f %s/prompt.sh ] && . %s/prompt.sh
' "$DATA_DIR" "$DATA_DIR"
        printf '%s
' "$MARK_END"
    } >> "$HOOK"
fi

echo "==> Listo."
echo "    Abra una terminal nueva o ejecute:  source $DATA_DIR/prompt.sh"
