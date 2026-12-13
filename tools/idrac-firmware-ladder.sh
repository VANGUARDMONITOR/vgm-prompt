#!/usr/bin/env bash
# VGM — Escalera de firmware iDRAC9
# Aplica los DUP (.BIN) en orden ascendente, validando cada salto y verificando
# la versión reportada por el iDRAC después de cada actualización.
#
# Uso:
#   idrac-firmware-ladder.sh --dir /ruta/con/DUPs [--yes] [--dry-run] [--force]
#
# Requisitos: root, ipmitool, /dev/ipmi0, los .BIN de Linux descargados de Dell.
set -uo pipefail

DIR=""
REAL_HOME=$(getent passwd "${SUDO_USER:-$USER}" 2>/dev/null | cut -d: -f6)
[ -n "$REAL_HOME" ] || REAL_HOME="$HOME"
ASSUME_YES=0
DRY=0
FORCE=0
ONLY=""
LOG="/var/log/vgm-idrac-ladder.log"
MIN_SIZE_MB=${VGM_MIN_SIZE_MB:-20}

while [ $# -gt 0 ]; do
    case "$1" in
        --dir) DIR="${2:-}"; shift ;;
        --dir=*) DIR="${1#*=}" ;;
        --yes|-y) ASSUME_YES=1 ;;
        --dry-run) DRY=1 ;;
        --force) FORCE=1 ;;
        --only) ONLY="${2:-}"; shift ;;
        --only=*) ONLY="${1#*=}" ;;
        -h|--help)
            sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
            exit 0 ;;
        *)
            if [ -d "$1" ]; then DIR="$1"; else echo "Opción desconocida: $1" >&2; exit 2; fi ;;
    esac
    shift
done

say(){ printf '\033[1;36m==>\033[0m %s\n' "$*" | tee -a "$LOG"; }
ok(){  printf '\033[1;32m  ✔\033[0m %s\n' "$*" | tee -a "$LOG"; }
warn(){ printf '\033[1;33m[!]\033[0m %s\n' "$*" | tee -a "$LOG"; }
die(){ printf '\033[1;31m[✘]\033[0m %s\n' "$*" | tee -a "$LOG"; exit 1; }

ver_ge(){ [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1)" = "$1" ]; }

# El iDRAC reporta a veces la versión truncada (3.15 en vez de 3.15.15.15).
ver_match(){
    case "$2" in "$1"*) return 0 ;; esac
    case "$1" in "$2"*) return 0 ;; esac
    return 1
}

ipmi(){ ipmitool "$@"; }
cur_version(){ ipmi mc info 2>/dev/null | awk -F': *' '/Firmware Revision/{print $2}' | tr -d ' '; }

# ---------- validaciones ----------
[ "$(id -u)" -eq 0 ] || die "Ejecute con sudo"
command -v ipmitool >/dev/null || die "ipmitool no está instalado"
if [ "${VGM_FAKE_IPMI:-0}" != "1" ]; then
    [ -e /dev/ipmi0 ] || die "no existe /dev/ipmi0 (módulos ipmi_devintf/ipmi_si)"
fi
[ -n "$DIR" ] && [ -d "$DIR" ] || die "Indique el directorio de los .BIN con --dir"

say "iDRAC firmware ladder — $(date '+%Y-%m-%d %H:%M:%S')"

MC_VER=$(cur_version)
[ -n "$MC_VER" ] || die "No pude leer la versión del iDRAC por IPMI"
say "Versión actual del iDRAC: $MC_VER"

MODEL=$(ipmi fru 2>/dev/null | awk -F': *' '/Product Name/{print $2}' | tr -d ' ')
[ -n "$MODEL" ] && say "Modelo: $MODEL"
case "$MODEL" in
    *R7[0-9]0*|*R6[0-9]0*|*R4[0-9]0*|"") : ;;
    *) warn "Modelo no esperado ($MODEL); continúo solo si es iDRAC9" ;;
esac

# ---------- inventario ----------
mapfile -t FILES < <(find "$DIR" -maxdepth 1 -type f -iname '*iDRAC*Firmware*.BIN' | sort)
[ "${#FILES[@]}" -gt 0 ] || die "No encontré archivos *iDRAC*Firmware*.BIN en $DIR"

say "Archivos encontrados: ${#FILES[@]}"
PLAN=()
for f in "${FILES[@]}"; do
    base=$(basename "$f")
    ver=$(printf '%s' "$base" | grep -oE '_([0-9]+\.){3}[0-9]+_' | tr -d '_' | head -1)
    if [ -z "$ver" ]; then
        warn "sin versión reconocible en el nombre: $base"; continue
    fi
    size_mb=$(( $(stat -c%s "$f") / 1000000 ))
    if [ "$size_mb" -lt "$MIN_SIZE_MB" ]; then
        warn "tamaño sospechoso ($size_mb MB): $base"; continue
    fi
    if ver_ge "$MC_VER" "$ver" || ver_match "$MC_VER" "$ver"; then
        say "ya cubierto: $ver (actual $MC_VER) — se omite"
        continue
    fi
    PLAN+=("$ver|$f")
done

[ "${#PLAN[@]}" -gt 0 ] || { ok "Nada por actualizar: ya está en la última versión del directorio"; exit 0; }

if [ -n "$ONLY" ]; then
    FILTERED=()
    for item in "${PLAN[@]}"; do
        case "${item%%|*}" in "$ONLY") FILTERED+=("$item") ;; esac
    done
    [ "${#FILTERED[@]}" -gt 0 ] || die "No hay paquete que coincida con --only $ONLY en $DIR"
    PLAN=("${FILTERED[@]}")
    say "Filtrado por --only: se aplicará solo $ONLY"
fi

# ordenar por versión
IFS=$'\n' PLAN=($(printf '%s\n' "${PLAN[@]}" | sort -t'|' -k1,1V)); unset IFS

say "Plan de actualización:"
prev="$MC_VER"
FIRST=1
for item in "${PLAN[@]}"; do
    v="${item%%|*}"
    printf '   %s  →  %s\n' "$prev" "$v" | tee -a "$LOG"
    # validar salto
    if ver_ge "$v" "5.00.00.00" && ! ver_ge "$prev" "3.30.30.30"; then
        if [ "$FORCE" != "1" ]; then
            die "Salto no soportado: $prev → $v. Falta llegar a 3.30.30.30 primero (use --force solo si Dell lo autoriza)."
        fi
        warn "Salto $prev → $v forzado con --force"
    fi
    prev="$v"
    FIRST=0
done

if [ "$DRY" = "1" ]; then
    say "Dry-run: no se aplicó nada."
    exit 0
fi

# ---------- ejecución ----------
for item in "${PLAN[@]}"; do
    v="${item%%|*}"
    f="${item#*|}"
    say "Aplicando $v  ($(basename "$f"))"

    if [ "$ASSUME_YES" != "1" ]; then
        printf '  ¿Continuar? [s/N] '
        read -r ans
        case "$ans" in s|S|si|SI|y|Y) : ;; *) die "Cancelado por el operador" ;; esac
    fi

    chmod +x "$f" 2>/dev/null || true
    for libdir in "$REAL_HOME/idrac-libs/usr/lib/x86_64-linux-gnu" "$REAL_HOME/idrac-libs/usr/lib/i386-linux-gnu" "$REAL_HOME/idrac-libs/usr/lib" "/usr/lib/i386-linux-gnu" "/usr/lib/x86_64-linux-gnu"; do
        [ -d "$libdir" ] && export LD_LIBRARY_PATH="$libdir${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    done
    if ! file "$f" 2>/dev/null | grep -qi 'ELF'; then
        warn "no parece un ELF; Dell DUP suele serlo, continúo"
    fi

    out=$(timeout 3600 "$f" 2>&1 | tee -a "$LOG")
    rc=${PIPESTATUS[0]}
    if [ "$rc" -ne 0 ]; then
        if printf '%s' "$out" | grep -qiE 'libstdc\+\+\.so\.5|libxml2\.so\.2'; then
            die "El DUP es de 32 bits y le faltan librerías antiguas. Vea la sección 'Librerías 32-bit' del README (libstdc++.so.5 + libxml2.so.2). iDRAC intacto."
        fi
        if printf '%s' "$out" | grep -qi 'not compatible with your system'; then
            die "El paquete $v no soporta este modelo (revise la rama: 14G usa 6.x, no 7.x). iDRAC intacto."
        fi
        if printf '%s' "$out" | grep -qiE 'minimum|version.*required|downgrade'; then
            printf '%s\n' "$out" | grep -iE 'minimum|required|downgrade|current version|target' | head -4 | sed 's/^/    /'
            die "El DUP $v exige una versión intermedia. iDRAC intacto."
        fi
        printf '%s\n' "$out" | tail -6 | sed 's/^/    /'
        die "El DUP $v terminó con código $rc. iDRAC intacto."
    fi

    say "Esperando a que el iDRAC vuelva con $v (hasta 20 min)"
    sleep "${VGM_WAIT_INITIAL:-45}"
    tries=0; seen=""
    while [ "$tries" -lt "${VGM_MAX_TRIES:-55}" ]; do
        if timeout 15 ipmitool mc info >/dev/null 2>&1; then
            seen=$(cur_version)
            [ -n "$seen" ] && printf '   reporta: %s\n' "$seen" | tee -a "$LOG"
            ver_match "$seen" "$v" && break
        fi
        sleep "${VGM_POLL_SLEEP:-20}"; tries=$((tries+1)); printf '.'
    done
    echo
    if ! ver_match "$seen" "$v"; then
        die "El iDRAC no llegó a $v (reporta '${seen:-sin respuesta}'). Detengo la escalera."
    fi
    ok "$v instalada y verificada"
done

say "Escalera completada. Versión final: $(cur_version)"
