# VGM PROMPT — tema cyberpunk para bash
# https://github.com/VANGUARDMONITOR/vgm-prompt
#
# Uso: source prompt.sh
# Desactivar: vgm_prompt_off

# --- colores -----------------------------------------------------------------
if [ -t 1 ] && [ -n "${TERM:-}" ] && [ "$TERM" != "dumb" ]; then
    _V_R=$'\033[0m'
    _V_RED=$'\033[1;38;5;203m'    # rojo neon (barras)
    _V_GRN=$'\033[1;38;5;46m'     # verde acido (link / rayo)
    _V_CYN=$'\033[1;38;5;51m'     # cian (hora, host)
    _V_AMB=$'\033[1;38;5;214m'    # ambar (contador, ruta)
    _V_MAG=$'\033[1;38;5;201m'    # magenta (separador)
    _V_WHT=$'\033[1;38;5;231m'    # blanco frio
    _V_DIM=$'\033[38;5;244m'
else
    _V_R=""; _V_RED=""; _V_GRN=""; _V_CYN=""; _V_AMB=""; _V_MAG=""; _V_WHT=""; _V_DIM=""
fi

VGM_CMD_COUNT=${VGM_CMD_COUNT:-0}
VGM_PROMPT_ON=1
VGM_IP_CACHE=""
VGM_IP_TIME=0
VGM_SHOW_IP=${VGM_SHOW_IP:-1}

_vgm_local_ip() {
    local now ip
    now=$SECONDS
    if [ $(( now - VGM_IP_TIME )) -lt 30 ] && [ -n "$VGM_IP_CACHE" ]; then
        printf '%s' "$VGM_IP_CACHE"
        return
    fi
    if command -v hostname >/dev/null 2>&1; then
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
    fi
    [ -z "$ip" ] && ip=${SSH_CLIENT%% *}
    VGM_IP_CACHE="$ip"
    VGM_IP_TIME=$now
    printf '%s' "$ip"
}

_vgm_prompt() {
    local exit_code=$?
    local ip link_color link_glyph path host user

    VGM_CMD_COUNT=$(( VGM_CMD_COUNT + 1 ))
    printf -v VGM_CMD_STR '%04d' "$VGM_CMD_COUNT"

    ip=$(_vgm_local_ip)
    if [ -n "$ip" ]; then
        link_color="$_V_GRN"; link_glyph="▲"
    else
        link_color="$_V_RED"; link_glyph="▼"
    fi

    user=${USER:-$(id -un)}
    host=${HOSTNAME%%.*}
    path=${PWD/#$HOME/~}

    local net="${link_color}[${link_glyph} NET·LINK"
    [ "$VGM_SHOW_IP" = "1" ] && [ -n "$ip" ] && net="${net} ${_V_DIM}${ip}${link_color}"
    net="${net}]${_V_R}"

    PS1="\n"
    PS1+="${_V_RED}▰▰▰${_V_R}  ${net}  "
    PS1+="${_V_CYN}[◉ \t]${_V_R}  "
    PS1+="${_V_AMB}[⚡ ${VGM_CMD_STR}]${_V_R}\n"
    PS1+="${_V_RED}▯${_V_R}\n"
    PS1+="${_V_RED}▯${_V_R} ${_V_WHT}${user}${_V_R} ${_V_MAG}▸${_V_R} ${_V_CYN}${host}${_V_R} ${_V_RED}▮${_V_R}  ${_V_GRN}⚡${_V_R} ${_V_AMB}${path}${_V_R} "
    return $exit_code
}

vgm_prompt_off() {
    local pc="${PROMPT_COMMAND:-}"
    pc="${pc//_vgm_prompt/}"
    pc="${pc%;}"
    PROMPT_COMMAND="$pc"
    PS1="${VGM_ORIG_PS1:-\u@\h:\w\$ }"
    VGM_PROMPT_ON=0
}

if [ -z "${VGM_ORIG_PS1:-}" ]; then
    VGM_ORIG_PS1="$PS1"
fi

case "${PROMPT_COMMAND:-}" in
    *_vgm_prompt*) : ;;
    *) PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND;}_vgm_prompt" ;;
esac
