# VGM PROMPT

Tema cyberpunk para bash: barras neón, **NET·LINK**, reloj, contador de comandos y ruta con rayo.

![VGM PROMPT](docs/screenshot.png)

## Qué muestra

```
▰▰▰  [▲ NET·LINK 192.168.1.14]  [◉ 23:29:18]  [⚡ 0002]
▯
▯ pgarcia ▸ CSL-DOMAIN-ANALYZER ▮  ⚡ /var/log
```

| Elemento | Significado | Color |
|---|---|---|
| `▰▰▰` / `▯` / `▮` | barra lateral | rojo neón |
| `▲ NET·LINK` | enlace de red activo (▼ rojo si no hay) | verde ácido |
| IP local | primera IPv4 del equipo | gris |
| `◉` hora | reloj al momento del prompt | cian |
| `⚡ NNNN` | contador de comandos de la sesión | ámbar |
| usuario | `$USER` | blanco |
| `▸` | separador | magenta |
| host | nombre corto del equipo | cian |
| `⚡ ruta` | directorio actual (`~` abreviado) | ámbar |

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
- Fuente con glifos `▰ ▯ ▮ ▸ ◉ ▲ ⚡ ` (Windows Terminal, Kitty, WezTerm, GNOME Terminal)

Si su fuente no trae algún glifo, cambie los caracteres en la sección de PS1 de `prompt.sh`.

## Licencia

MIT
