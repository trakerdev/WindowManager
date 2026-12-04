# WindowManager — Fluxbox WhiteSur Dark Desktop (Debian / ARM SBC & Termux)

Instaladores automatizados e idempotentes que transforman **Fluxbox** en un entorno gráfico ligero, oscuro y moderno inspirado en **WhiteSur Dark (macOS / Pantheon)**, optimizado para escritorios remotos de baja latencia (**xRDP** / **TigerVNC**) en placas ARM64 (como **NanoPi NEO3**, Raspberry Pi) y dispositivos Android con **Termux**.

Desarrollado por **[Traker (`@trakerdev`)](https://trakerdev.github.io/)**.

---

## Capturas de pantalla

### Debian 12 / ARM SBC (`setup_fluxbox_whitesur.sh`)
![Captura Debian WhiteSur Fluxbox](screenshot_deb.png)

### Termux Android (`setup_termux_whitesur.sh`)
![Captura Termux WhiteSur Fluxbox](screenshot_termux.png)

---

## Características principales

* **Estética WhiteSur Dark nativa:** Barra superior oscura (`#1c1c1e`) estilo macOS/Wingpanel con acceso **Aplicaciones** a la izquierda, reloj centrado, métricas del sistema en vivo (`CPU`, `RAM`, `°C`) integradas con fondo sólido continuo y bandeja del sistema a la derecha.
* **Botones de ventana circulares XPM (24×24 px):** Botones tipo semáforo (`Minimizar`, `Maximizar`, `Cerrar`) agrupados a la derecha sin repetición de mosaico ni fondos negros en sesiones sin compositor 3D.
* **Dock inferior compacto y adaptable al contenido con Tint2 (`LST`):** Se ajusta dinámicamente al ancho de las aplicaciones ancladas más las ventanas abiertas/minimizadas (sin ocupar el 100 % de la pantalla); tanto la barra superior como el dock quedan detrás al maximizar ventanas.
* **Tema GTK e iconos oficiales:** Descarga e instala automáticamente [WhiteSur-gtk-theme](https://github.com/vinceliuice/WhiteSur-gtk-theme) y [WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme).
* **Lanzador rápido Rofi estilo Slingshot:** Cuadrícula oscura de aplicaciones (`4x3`) con búsqueda instantánea (`Super`, `Alt + Espacio` o clic en **Aplicaciones**).
* **Fondo de pantalla automático:** Descarga e instala `wallpaper.jpg` directamente desde este repositorio en `~/.fluxbox/backgrounds/wallpaper.jpg` y lo aplica con `feh`.
* **Terminal estilizada:** `xfce4-terminal` preconfigurada con tipografía **Fira Code** y paleta oscura WhiteSur.
* **Optimización remota:** Ajustes de compresión, `tcp_nodelay` y caché de bitmaps en `/etc/xrdp/xrdp.ini`, además de detección automática de IP local y **Tailscale VPN**.

---

## Instalación rápida

### Opción 1: Debian 12 / Ubuntu / Placas ARM (NanoPi, Raspberry Pi)

Ejecuta el script con tu usuario normal (**sin `sudo`**; el asistente solicitará permisos únicamente cuando sea necesario):

```bash
wget -O setup_fluxbox_whitesur.sh https://raw.githubusercontent.com/trakerdev/WindowManager/main/setup_fluxbox_whitesur.sh
chmod +x setup_fluxbox_whitesur.sh
./setup_fluxbox_whitesur.sh
```

Al finalizar, el script mostrará tu **IP Local (LAN)** y tu **IP de Tailscale** listas para conectarte vía **RDP (puerto 3389)** desde Remmina u otro cliente compatible.

---

### Opción 2: Termux en Android

Ejecuta el instalador dentro de **Termux**:

```bash
pkg install -y wget
wget -O setup_termux_whitesur.sh https://raw.githubusercontent.com/trakerdev/WindowManager/main/setup_termux_whitesur.sh
chmod +x setup_termux_whitesur.sh
./setup_termux_whitesur.sh
```

#### Modos de uso en Termux:
1. **Pantalla local en el teléfono (acelerado):** Ejecuta `iniciar-x11` y abre la app **Termux:X11** en Android.
2. **Escritorio remoto desde PC:** Ejecuta `iniciar-vnc` y conéctate desde Remmina (protocolo VNC) al puerto `5901`.

---

## Atajos de teclado incluidos

| Atajo | Acción |
| :--- | :--- |
| `Super` / `Alt + Espacio` | Abrir lanzador de aplicaciones (Rofi) |
| `Super + Enter` / `Super + T` | Abrir Terminal (`xfce4-terminal`) |
| `Super + E` | Abrir Gestor de archivos (`pcmanfm`) |
| `Super + Q` / `Alt + F4` | Cerrar ventana activa |
| `Super + Flecha Arriba` | Maximizar ventana |
| `Super + Flecha Abajo` | Minimizar ventana |
| `Super + Izquierda / Derecha` | Ajustar ventana a mitad izquierda o derecha (Tiling) |
| `Alt + Clic Izquierdo` | Arrastrar ventana desde cualquier punto |
| `Alt + Clic Derecho` | Redimensionar ventana desde cualquier esquina |

---

## Desinstalación completa

Puedes ejecutar el desinstalador automático incluido (`uninstall.sh`), que detecta automáticamente si estás en **Debian** o en **Termux**, limpia las configuraciones visuales, temas e iconos y te pregunta si deseas purgar también los paquetes gráficos:

```bash
wget -O uninstall.sh https://raw.githubusercontent.com/trakerdev/WindowManager/main/uninstall.sh
chmod +x uninstall.sh
./uninstall.sh
```

### Desinstalación manual rápida

#### Debian 12 / Ubuntu / ARM SBC
```bash
sudo systemctl disable --now xrdp 2>/dev/null || true
rm -rf ~/.fluxbox ~/.config/tint2 ~/.config/rofi ~/.config/xfce4/terminal ~/.psensor
rm -rf ~/.themes/WhiteSur* ~/.icons/WhiteSur*
rm -f ~/.xsession ~/.Xresources ~/.gtkrc-2.0 ~/.config/gtk-3.0/settings.ini
sudo apt purge -y fluxbox xrdp tint2 rofi feh psensor lxtask lxappearance && sudo apt autoremove -y
```

#### Termux (Android)
```bash
vncserver -kill :1 2>/dev/null || true
pkill -f "termux.x11" 2>/dev/null || true
rm -f "$PREFIX/bin/iniciar-x11" "$PREFIX/bin/iniciar-vnc" "$PREFIX/bin/getent" "$PREFIX/bin/sudo"
rm -rf ~/.fluxbox ~/.vnc ~/.config/tint2 ~/.config/rofi ~/.config/xfce4/terminal
rm -rf ~/.themes/WhiteSur* ~/.icons/WhiteSur*
rm -f ~/.gtkrc-2.0 ~/.config/gtk-3.0/settings.ini
pkg uninstall -y fluxbox tigervnc termux-x11-nightly tint2 rofi feh pcmanfm xfce4-terminal && pkg autoclean
```

---

## Créditos y software utilizado

* **[Fluxbox](http://fluxbox.org/)** — Gestor de ventanas ultraligero para X11.
* **[xRDP](https://github.com/neutrinolabs/xrdp)** & **[TigerVNC](https://tigervnc.org/)** — Servidores de escritorio remoto.
* **[Termux:X11](https://github.com/termux/termux-x11)** — Servidor gráfico X11 nativo para Android.
* **[WhiteSur GTK Theme & Icon Theme](https://github.com/vinceliuice/WhiteSur-gtk-theme)** — Diseño visual e iconografía por *vinceliuice*.
* **[Tint2](https://gitlab.com/o9000/tint2)** — Dock inferior compacto con ventanas abiertas y métricas en vivo sin compositor.
* **[Rofi](https://github.com/davatorium/rofi)** — Lanzador de aplicaciones por *Dave Davenport*.
* **[Feh](https://feh.finalrewind.org/)** — Visor y gestor ligero de fondos de pantalla para X11.
* **[XFCE4 Terminal](https://docs.xfce.org/apps/terminal/start)**, **[PCManFM](https://wiki.lxde.org/en/PCManFM)**, **[LXTask](https://wiki.lxde.org/en/LXTask)** & **[Psensor](https://wpitchoune.net/psensor/)** — Utilidades ligeras de escritorio y monitoreo.
* **[Inter](https://rsms.me/inter/)** & **[Fira Code](https://github.com/tonsky/FiraCode)** — Tipografías de interfaz y programación.

---

**by traker** — [trakerdev.github.io](https://trakerdev.github.io/)
