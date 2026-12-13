#! bash oh-my-bash.module
# VGM TRON — tema para Oh My Bash
# https://github.com/VANGUARDMONITOR/vgm-prompt

VGM_TRON_COUNT=0
VGM_TRON_IP_CACHE=""
VGM_TRON_IP_TIME=0
VGM_TRON_SHOW_IP=${VGM_TRON_SHOW_IP:-1}

VGM_RED='\[\e[1;38;5;203m\]'
VGM_GRN='\[\e[1;38;5;46m\]'
VGM_CYN='\[\e[1;38;5;51m\]'
VGM_AMB='\[\e[1;38;5;214m\]'
VGM_MAG='\[\e[1;38;5;201m\]'
VGM_WHT='\[\e[1;38;5;231m\]'
VGM_DIM='\[\e[38;5;244m\]'
VGM_NC='\[\e[0m\]'

_vgm_tron_ip() {
    local now ip
    now=${SECONDS:-0}
    if [ $(( now - VGM_TRON_IP_TIME )) -lt 30 ] && [ -n "$VGM_TRON_IP_CACHE" ]; then
        printf '%s' "$VGM_TRON_IP_CACHE"
        return
    fi
    if command -v hostname >/dev/null 2>&1; then
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
    fi
    [ -z "$ip" ] && ip=${SSH_CLIENT%% *}
    VGM_TRON_IP_CACHE="$ip"
    VGM_TRON_IP_TIME=$now
    printf '%s' "$ip"
}

function _omb_theme_PROMPT_COMMAND() {
    local ip glyph net path count
    VGM_TRON_COUNT=$(( VGM_TRON_COUNT + 1 ))
    printf -v count '%04d' "$VGM_TRON_COUNT"

    ip=$(_vgm_tron_ip)
    if [ -n "$ip" ]; then glyph="▲"; else glyph="▼"; ip=""; fi

    net="${VGM_GRN}[${glyph} NET·LINK"
    if [ "$VGM_TRON_SHOW_IP" = "1" ] && [ -n "$ip" ]; then
        net="${net} ${VGM_DIM}${ip}"
    fi
    net="${net}${VGM_GRN}]${VGM_NC}"

    path="${PWD/#$HOME/~}"

    PS1="\n${VGM_RED}▰▰▰${VGM_NC}  ${net}  "
    PS1+="${VGM_CYN}[◉ \t]${VGM_NC}  "
    PS1+="${VGM_AMB}[⚡ ${count}]${VGM_NC}\n"
    PS1+="${VGM_RED}▌${VGM_NC}\n"
    PS1+="${VGM_RED}▌${VGM_NC} ${VGM_WHT}${USER}${VGM_NC} ${VGM_MAG}▸${VGM_NC} ${VGM_CYN}${HOSTNAME%%.*}${VGM_NC} ${VGM_RED}▮${VGM_NC}  ${VGM_GRN}⚡${VGM_NC} ${VGM_AMB}${path}${VGM_NC} "
}

if declare -F _omb_util_add_prompt_command >/dev/null 2>&1; then
    _omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
else
    PROMPT_COMMAND="_omb_theme_PROMPT_COMMAND${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
_omb_theme_PROMPT_COMMAND
