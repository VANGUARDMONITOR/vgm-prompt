# VGM PROMPT

Tema cyberpunk para bash: barras neón, **NET·LINK**, reloj, contador de comandos y ruta con rayo.

![VGM PROMPT](docs/screenshot.png)

## Qué muestra

```
▰▰▰  [▲ NET·LINK 192.168.1.14]  [◉ 23:29:18]  [⚡ 0002]
▌
▌ pgarcia ▸ CSL-DOMAIN-ANALYZER ▮  ⚡ /var/log
```

| Elemento | Significado | Color |
|---|---|---|
| `▰▰▰` / `▌` / `▮` | barra lateral | rojo neón |
| `▲ NET·LINK` | enlace de red activo (▼ rojo si no hay) | verde ácido |
| IP local | primera IPv4 del equipo | gris |
| `◉` hora | reloj al momento del prompt | cian |
| `⚡ NNNN` | contador de comandos de la sesión | ámbar |
| usuario | `$USER` | blanco |
| `▸` | separador | magenta |
| host | nombre corto del equipo | cian |
| `⚡ ruta` | directorio actual (`~` abreviado) | ámbar |

## Todo en uno (banner + prompt)

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/full-install.sh | sudo bash -s -- --theme csl
```

Instala el banner de login (tema CSL Tron, purgando lo anterior) y deja el prompt de Oh My Bash a juego, para el usuario que ejecuta `sudo`. Con `--no-banner` o `--no-prompt` se omite cada parte.

## Instalación

*Por usuario (recomendado, sin sudo):*

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/install.sh | bash
```

Deja el tema en `~/.local/share/vgm-prompt/prompt.sh` y un bloque en `~/.bashrc`.
Abra una terminal nueva o ejecute `source ~/.local/share/vgm-prompt/prompt.sh`.

*Para todos los usuarios:*

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/install.sh | sudo bash -s -- --system
```

## Opciones

```bash
install.sh [--user|--system] [--uninstall] [--dry-run]
```

## Oh My Bash (OMB)

Si usa Oh My Bash, hay un tema equivalente que respeta su `scm_prompt_info` y su historial:

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/omb/install.sh | bash
```

Copia el tema en `~/.oh-my-bash/themes/vgm-tron/` y pone `OSH_THEME="vgm-tron"` en `~/.bashrc` (con respaldo y memoria del tema anterior).

![Tema OMB](docs/screenshot-omb.png)

Desinstalar:

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/omb/install.sh | bash -s -- --uninstall
```

## iDRAC: escalera de firmware

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/tools/idrac-firmware-ladder.sh -o /tmp/idrac-ladder.sh
chmod +x /tmp/idrac-ladder.sh
sudo /tmp/idrac-ladder.sh --dir /ruta/con/DUPs --dry-run   # ver el plan
sudo /tmp/idrac-ladder.sh --dir /ruta/con/DUPs             # aplicar
```

Valida: root, `ipmitool`, `/dev/ipmi0`, tamaño y nombre de cada DUP, orden de versiones, saltos no soportados (exige llegar a 3.30.30.30 antes de 5.x) y verifica la versión reportada por el iDRAC tras cada paso. Si algo no cuadra, se detiene sin seguir.

## Librerías 32-bit (DUPs antiguos)

Los paquetes de iDRAC de 2018-2019 son binarios de 32 bits y piden `libstdc++.so.5` y `libxml2.so.2`. En Ubuntu 24.04 no vienen instalados:

```bash
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y libxml2:i386

mkdir -p ~/idrac-libs
cd /tmp
curl -fsSLO http://archive.debian.org/debian/pool/main/g/gcc-3.3/libstdc++5_3.3.6-18_i386.deb
dpkg-deb -x libstdc++5_3.3.6-18_i386.deb ~/idrac-libs
```

`idrac-firmware-ladder.sh` detecta `~/idrac-libs` y añade `LD_LIBRARY_PATH` automáticamente antes de ejecutar cada DUP.

## Configuración

| Variable | Efecto |
|---|---|
| `VGM_SHOW_IP=0` | oculta la IP del bloque NET·LINK |

```bash
export VGM_SHOW_IP=0   # antes de sourcear prompt.sh
```

## Desinstalar

```bash
curl -fsSL https://raw.githubusercontent.com/VANGUARDMONITOR/vgm-prompt/main/install.sh | bash -s -- --uninstall
```

O dentro de la sesión: `vgm_prompt_off`

## Requisitos

- bash 4+
- Terminal con soporte de 256 colores
- Fuente con glifos `▰ ▌ ▮ ▸ ◉ ▲ ⚡ ` (Windows Terminal, Kitty, WezTerm, GNOME Terminal)

Si su fuente no trae algún glifo, cambie los caracteres en la sección de PS1 de `prompt.sh`.

## Licencia

MIT
