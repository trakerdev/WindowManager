#!/data/data/com.termux/files/usr/bin/bash
set -e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

REPO_RAW_URL="https://raw.githubusercontent.com/trakerdev/WindowManager/main"

if [ -z "$TERMUX_VERSION" ] && [ ! -d "/data/data/com.termux" ]; then
  echo -e "${YELLOW}[!] ERROR: Este script está diseñado específicamente para Termux en Android.${NC}"
  exit 1
fi

clear
echo -e "${CYAN}=================================================================${NC}"
echo -e "${BOLD}  INSTALADOR DE ENTORNO GRÁFICO WHITESUR DARK PARA TERMUX${NC}"
echo -e "${CYAN}=================================================================${NC}"
echo -e "  Configura un entorno gráfico completo en Android con soporte"
echo -e "  para Termux:X11 (local) y TigerVNC (remoto desde PC)."
echo ""
echo -e "${BOLD}  Componentes y créditos de software incluido:${NC}"
echo -e "   • ${BLUE}Termux X11 Repo${NC}      - Entorno gráfico X11 nativo para Android"
echo -e "   • ${BLUE}Fluxbox${NC}              - Gestor de ventanas ultraligero (fluxbox.org)"
echo -e "   • ${BLUE}TigerVNC & Termux:X11${NC}- Servidores de pantalla local y remota"
echo -e "   • ${BLUE}WhiteSur GTK & Icons${NC} - Tema e iconos estilo macOS por vinceliuice"
echo -e "   • ${BLUE}Tint2 Dock & Stats${NC}   - Dock compacto adaptable al contenido y stats en vivo"
echo -e "   • ${BLUE}Rofi${NC}                 - Lanzador rápido de aplicaciones (Dave Davenport)"
echo -e "   • ${BLUE}XFCE4 Terminal${NC}       - Emulador de terminal estilizado (XFCE Team)"
echo -e "   • ${BLUE}PCManFM & Htop${NC}       - Gestor de archivos y monitor de procesos"
echo -e "   • ${BLUE}Feh${NC}                  - Gestor ligero de fondo de pantalla (Tom Gilbert)"
echo -e "   • ${BLUE}Inter & Fira Code${NC}    - Tipografías de interfaz y código"
echo ""
echo -e "${CYAN}-----------------------------------------------------------------${NC}"
echo -e "  ${BOLD}by traker${NC} | https://github.com/trakerdev/WindowManager"
echo -e "${CYAN}=================================================================${NC}"
echo ""
sleep 2

# -----------------------------------------------------------------
# PASO 1: Habilitar repositorio x11-repo e instalar paquetes
# -----------------------------------------------------------------
echo -e "${BOLD}[1/8] Habilitando x11-repo y validando paquetes en Termux...${NC}"
pkg update -y
pkg install -y x11-repo

REQUIRED_PKGS=(
  fluxbox tigervnc termux-x11-nightly git sassc
  gtk2 gtk3 gtk-engine-murrine gtk-update-icon-cache
  rofi xfce4-terminal pcmanfm tint2 htop feh dbus
  xorg-xsetroot xorg-xrdb fontconfig freetype
  wget curl unzip which findutils sed grep
)

for pkg_name in "${REQUIRED_PKGS[@]}"; do
  if dpkg -s "$pkg_name" >/dev/null 2>&1; then
    echo -e "  ${GREEN}[OK]${NC} $pkg_name ya está instalado."
  else
    echo -e "  ${YELLOW}[INSTALANDO]${NC} $pkg_name..."
    pkg install -y "$pkg_name" || echo -e "  ${YELLOW}[AVISO]${NC} Paquete opcional $pkg_name omitido."
  fi
done

# Capa de compatibilidad POSIX/Linux para scripts externos (WhiteSur)
if ! command -v getent >/dev/null 2>&1; then
  cat << 'GETENT' > "$PREFIX/bin/getent"
#!/data/data/com.termux/files/usr/bin/bash
[ "$1" = "passwd" ] && echo "$(whoami):x:$(id -u):$(id -g):Termux User:$HOME:$SHELL" && exit 0
exit 1
GETENT
  chmod +x "$PREFIX/bin/getent"
fi

if ! command -v sudo >/dev/null 2>&1; then
  cat << 'SUDO' > "$PREFIX/bin/sudo"
#!/data/data/com.termux/files/usr/bin/bash
exec "$@"
SUDO
  chmod +x "$PREFIX/bin/sudo"
fi
echo -e "  ${GREEN}[OK]${NC} Paquetes y capa de compatibilidad verificados."
echo ""

# -----------------------------------------------------------------
# PASO 2: Descargar e instalar fuentes Inter y Fira Code
# -----------------------------------------------------------------
echo -e "${BOLD}[2/8] Instalando fuentes Inter y Fira Code en ~/.local/share/fonts...${NC}"
mkdir -p "$HOME/.local/share/fonts"
if [ ! -f "$HOME/.local/share/fonts/FiraCode-Regular.ttf" ]; then
  wget -qO "$HOME/.local/share/fonts/FiraCode-Regular.ttf" \
    "https://github.com/tonsky/FiraCode/raw/master/distr/ttf/FiraCode-Regular.ttf" || true
fi
if [ ! -f "$HOME/.local/share/fonts/Inter-Regular.ttf" ]; then
  wget -qO "$HOME/.local/share/fonts/Inter-Regular.ttf" \
    "https://github.com/rsms/inter/raw/master/docs/font-files/Inter-Regular.ttf" || true
fi
fc-cache -f "$HOME/.local/share/fonts" 2>/dev/null || true
echo -e "  ${GREEN}[OK]${NC} Caché de fuentes actualizada."
echo ""

# -----------------------------------------------------------------
# PASO 3: Instalar temas oficiales WhiteSur Dark, Iconos y Wallpaper
# -----------------------------------------------------------------
echo -e "${BOLD}[3/8] Validando e instalando WhiteSur GTK Theme, Iconos y Wallpaper...${NC}"
mkdir -p "$HOME/.themes" "$HOME/.icons" "$HOME/.fluxbox/backgrounds"

if [ -d "$HOME/.themes/WhiteSur-Dark" ]; then
  echo -e "  ${GREEN}[OK]${NC} Tema GTK WhiteSur-Dark ya existe."
else
  echo -e "  ${YELLOW}[INSTALANDO]${NC} Clonando e instalando WhiteSur-gtk-theme..."
  rm -rf "$TMPDIR/whitesur-build"
  mkdir -p "$TMPDIR/whitesur-build"
  git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$TMPDIR/whitesur-build/WhiteSur-gtk-theme"
  find "$TMPDIR/whitesur-build/WhiteSur-gtk-theme" -type f -name "*.sh" -exec sed -i "s|/tmp|$TMPDIR|g" {} +
  bash "$TMPDIR/whitesur-build/WhiteSur-gtk-theme/install.sh" -d "$HOME/.themes" -c Dark -t blue -N glassy --round
fi

if [ -d "$HOME/.icons/WhiteSur" ]; then
  echo -e "  ${GREEN}[OK]${NC} Iconos WhiteSur ya existen."
else
  echo -e "  ${YELLOW}[INSTALANDO]${NC} Clonando e instalando WhiteSur-icon-theme..."
  rm -rf "$TMPDIR/whitesur-build"
  mkdir -p "$TMPDIR/whitesur-build"
  git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMPDIR/whitesur-build/WhiteSur-icon-theme"
  find "$TMPDIR/whitesur-build/WhiteSur-icon-theme" -type f -name "*.sh" -exec sed -i "s|/tmp|$TMPDIR|g" {} +
  bash "$TMPDIR/whitesur-build/WhiteSur-icon-theme/install.sh" -d "$HOME/.icons" -t default
fi
rm -rf "$TMPDIR/whitesur-build"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WALLPAPER_DEST="$HOME/.fluxbox/backgrounds/wallpaper.jpg"
if [ -f "$SCRIPT_DIR/wallpaper.jpg" ]; then
  cp "$SCRIPT_DIR/wallpaper.jpg" "$WALLPAPER_DEST"
  echo -e "  ${GREEN}[OK]${NC} Wallpaper local copiado a $WALLPAPER_DEST."
else
  echo -e "  ${YELLOW}[DESCARGANDO]${NC} Obteniendo wallpaper.jpg desde $REPO_RAW_URL..."
  if curl -fsSL "$REPO_RAW_URL/wallpaper.jpg" -o "$WALLPAPER_DEST"; then
    echo -e "  ${GREEN}[OK]${NC} Wallpaper descargado correctamente en $WALLPAPER_DEST."
  else
    echo -e "  ${YELLOW}[AVISO]${NC} No se pudo descargar wallpaper.jpg; se usará color sólido de respaldo."
  fi
fi
echo ""

# -----------------------------------------------------------------
# PASO 4: Crear tema Fluxbox 'WhiteSurDark' con botones circulares XPM
# -----------------------------------------------------------------
echo -e "${BOLD}[4/8] Generando tema Fluxbox 'WhiteSurDark' y botones circulares...${NC}"
mkdir -p "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps"
[ -f "$HOME/.fluxbox/init" ] && cp "$HOME/.fluxbox/init" "$HOME/.fluxbox/init.bak.$(date +%s)"
[ ! -f "$HOME/.fluxbox/init" ] && (cp "$PREFIX/share/fluxbox/init" "$HOME/.fluxbox/init" 2>/dev/null || touch "$HOME/.fluxbox/init")

make_circle_xpm() {
  local file="$1"
  local fill="$2"
  local bg="$3"
  cat << XPM > "$file"
/* XPM */
static char * btn_xpm[] = {
"24 24 2 1",
". c $bg",
"+ c $fill",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"..........++++..........",
"........++++++++........",
".......++++++++++.......",
".......++++++++++.......",
"......++++++++++++......",
"......++++++++++++......",
"......++++++++++++......",
"......++++++++++++......",
".......++++++++++.......",
".......++++++++++.......",
"........++++++++........",
"..........++++..........",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................"};
XPM
}

make_circle_xpm "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps/min.xpm" "#ffbd2e" "#2c2c2e"
make_circle_xpm "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps/max.xpm" "#28c940" "#2c2c2e"
make_circle_xpm "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps/close.xpm" "#ff5f56" "#2c2c2e"
make_circle_xpm "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps/unfocus.xpm" "#585858" "#242426"

cat << 'THEME' > "$HOME/.fluxbox/styles/WhiteSurDark/theme.cfg"
*font: Inter-9

toolbar.bevelWidth: 0
toolbar.borderWidth: 0
toolbar.height: 28
toolbar.justify: center
toolbar: flat
toolbar.color: #1c1c1e
toolbar.clock: flat
toolbar.clock.color: #1c1c1e
toolbar.clock.textColor: #f5f5f7
toolbar.workspace: flat
toolbar.workspace.color: #1c1c1e
toolbar.workspace.textColor: #f5f5f7
toolbar.iconbar.empty: flat
toolbar.iconbar.empty.color: #1c1c1e
toolbar.iconbar.focused: flat
toolbar.iconbar.focused.color: #1c1c1e
toolbar.iconbar.focused.textColor: #1c1c1e
toolbar.iconbar.unfocused: flat
toolbar.iconbar.unfocused.color: #1c1c1e
toolbar.iconbar.unfocused.textColor: #1c1c1e
toolbar.button: flat
toolbar.button.color: #1c1c1e
toolbar.button.picColor: #f5f5f7

window.title.height: 28
window.justify: center
window.borderWidth: 1
window.borderColor: #3a3a3c
window.bevelWidth: 0
window.roundCorners: None

window.title.focus: flat
window.title.focus.color: #2c2c2e
window.title.unfocus: flat
window.title.unfocus.color: #242426

window.label.focus: flat
window.label.focus.color: #2c2c2e
window.label.focus.textColor: #f5f5f7
window.label.unfocus: flat
window.label.unfocus.color: #242426
window.label.unfocus.textColor: #8e8e93

window.button.focus: flat
window.button.focus.color: #2c2c2e
window.button.focus.picColor: #f5f5f7
window.button.unfocus: flat
window.button.unfocus.color: #242426
window.button.unfocus.picColor: #585858
window.button.pressed: flat
window.button.pressed.color: #2c2c2e

window.iconify.pixmap: min.xpm
window.iconify.unfocus.pixmap: unfocus.xpm
window.iconify.pressed.pixmap: min.xpm

window.maximize.pixmap: max.xpm
window.maximize.unfocus.pixmap: unfocus.xpm
window.maximize.pressed.pixmap: max.xpm

window.close.pixmap: close.xpm
window.close.unfocus.pixmap: unfocus.xpm
window.close.pressed.pixmap: close.xpm

menu.borderWidth: 1
menu.borderColor: #3a3a3c
menu.titleHeight: 26
menu.itemHeight: 24
menu.roundCorners: TopLeft TopRight BottomLeft BottomRight
menu.title: flat
menu.title.color: #2c2c2e
menu.title.textColor: #f5f5f7
menu.frame: flat
menu.frame.color: #1c1c1e
menu.frame.textColor: #e5e5ea
menu.hilite: flat
menu.hilite.color: #0a84ff
menu.hilite.textColor: #ffffff
THEME
echo -e "  ${GREEN}[OK]${NC} Tema WhiteSurDark creado."
echo ""

# -----------------------------------------------------------------
# PASO 5: Configurar Rofi (Slingshot Dark), Tint2 (Dock compacto LST) y Stats superiores
# -----------------------------------------------------------------
echo -e "${BOLD}[5/8] Configurando Rofi, dock inferior Tint2 (compacto LST) y stats...${NC}"
mkdir -p "$HOME/.config/rofi" "$HOME/.config/tint2"

cat << 'ROFI' > "$HOME/.config/rofi/slingshot.rasi"
configuration {
    modi: "drun";
    show-icons: true;
    icon-theme: "WhiteSur";
    drun-display-format: "{name}";
    font: "Inter 10";
    display-drun: "";
}

* {
    bg: #1c1c1e;
    bg-alt: #2c2c2e;
    fg: #f5f5f7;
    fg-muted: #8e8e93;
    accent: #0a84ff;
    border-col: #3a3a3c;
    background-color: transparent;
    text-color: @fg;
}

window {
    location: northwest;
    anchor: northwest;
    x-offset: 8px;
    y-offset: 34px;
    width: 520px;
    background-color: @bg;
    border: 1px;
    border-color: @border-col;
    border-radius: 10px;
    padding: 14px;
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 12px;
}

inputbar {
    background-color: @bg-alt;
    border: 1px;
    border-color: #3a3a3c;
    border-radius: 6px;
    padding: 6px 10px;
    margin: 0px 60px;
    children: [ prompt, entry ];
}

prompt {
    text-color: @fg-muted;
    padding: 0px 8px 0px 0px;
}

entry {
    placeholder: "Buscar aplicaciones...";
    placeholder-color: @fg-muted;
}

listview {
    columns: 4;
    lines: 3;
    spacing: 8px;
    fixed-height: true;
    scrollbar: false;
}

element {
    orientation: vertical;
    padding: 10px 6px;
    border-radius: 8px;
    spacing: 6px;
}

element selected {
    background-color: @accent;
    text-color: #ffffff;
}

element-icon {
    size: 40px;
    horizontal-align: 0.5;
}

element-text {
    horizontal-align: 0.5;
    text-color: inherit;
    font: "Inter 9";
}
ROFI

# Dock inferior compacto estilo macOS usando tint2 con ventanas abiertas (LST)
cat << 'TINT2' > "$HOME/.config/tint2/tint2rc"
rounded = 12
border_width = 1
border_sides = TBLR
background_color = #1c1c1e 92
border_color = #3a3a3c 100

rounded = 8
border_width = 0
background_color = #ffffff 22
border_color = #000000 0

rounded = 8
border_width = 1
border_sides = B
background_color = #ffffff 8
border_color = #0a84ff 100

panel_items = LST
panel_size = 640 54
panel_shrink = 1
panel_margin = 0 8
panel_padding = 8 6 8
panel_background_id = 1
wm_menu = 0
panel_dock = 0
panel_position = bottom center horizontal
panel_layer = bottom
panel_monitor = all
strut_policy = none

separator = new
separator_background_id = 0
separator_color = #3a3a3c 100
separator_style = line
separator_size = 1
separator_padding = 6 8

launcher_padding = 4 2 6
launcher_background_id = 0
launcher_icon_background_id = 2
launcher_icon_size = 38
launcher_icon_asb = 100 0 0
launcher_icon_theme = WhiteSur
launcher_item_app = /data/data/com.termux/files/usr/share/applications/xfce4-terminal.desktop
launcher_item_app = /data/data/com.termux/files/usr/share/applications/pcmanfm.desktop

taskbar_mode = single_desktop
taskbar_distribute_size = 0
taskbar_padding = 2 0 4
taskbar_background_id = 0
taskbar_active_background_id = 0
task_icon = 1
task_text = 0
task_centered = 0
task_maximum_size = 44 42
task_padding = 4 2 4
task_icon_asb = 100 0 0
task_active_icon_asb = 100 0 0
task_iconified_icon_asb = 65 0 0
task_background_id = 0
task_active_background_id = 2
task_iconified_background_id = 3
mouse_left = toggle_iconify
mouse_middle = close
mouse_right = shade
TINT2

# Script ligero de stats en vivo (RAM / Carga) para Termux
cat << 'STATS_SH' > "$HOME/.fluxbox/sys_stats.sh"
#!/data/data/com.termux/files/usr/bin/bash
MEM=$(free -m 2>/dev/null | awk '/Mem:/ {printf "%d/%dMB", $3, $2}')
LOAD=$(cut -d' ' -f1 /proc/loadavg 2>/dev/null || echo "0.0")
echo "Load ${LOAD} | RAM ${MEM}"
STATS_SH
chmod +x "$HOME/.fluxbox/sys_stats.sh"

cat << 'STATS_RC' > "$HOME/.config/tint2/stats.tint2rc"
rounded = 0
border_width = 0
background_color = #1c1c1e 100
border_color = #000000 0

panel_items = E
panel_size = 210 28
panel_shrink = 0
panel_margin = 10 0
panel_padding = 6 0 6
panel_background_id = 1
wm_menu = 0
panel_dock = 0
panel_position = top right horizontal
panel_layer = bottom
panel_monitor = all
strut_policy = none

execp = new
execp_command = ~/.fluxbox/sys_stats.sh
execp_interval = 4
execp_has_icon = 0
execp_cache_icon = 0
execp_continuous = 0
execp_markup = 0
execp_lclick_command = xfce4-terminal -e htop
execp_font = Inter 9
execp_font_color = #e5e5ea 100
execp_padding = 2 0
execp_background_id = 0
execp_centered = 1
STATS_RC
echo -e "  ${GREEN}[OK]${NC} Rofi, dock Tint2 adaptable al contenido (LST) y stats listos."
echo ""

# -----------------------------------------------------------------
# PASO 6: Configurar ~/.fluxbox/init, menú y atajos
# -----------------------------------------------------------------
echo -e "${BOLD}[6/8] Configurando ~/.fluxbox/init, menú y teclas...${NC}"
set_init_key() {
  local key="$1"
  local val="$2"
  if grep -q "^${key}:" "$HOME/.fluxbox/init"; then
    sed -i "s|^${key}:.*|${key}: ${val}|" "$HOME/.fluxbox/init"
  else
    echo "${key}: ${val}" >> "$HOME/.fluxbox/init"
  fi
}

set_init_key "session.styleFile" "$HOME/.fluxbox/styles/WhiteSurDark/theme.cfg"
set_init_key "session.screen0.toolbar.widthPercent" "100"
set_init_key "session.screen0.toolbar.placement" "TopCenter"
set_init_key "session.screen0.toolbar.layer" "Desktop"
set_init_key "session.screen0.toolbar.maxOver" "true"
set_init_key "session.screen0.fullMaximization" "false"
set_init_key "session.screen0.maxIgnoreIncrement" "true"
set_init_key "session.screen0.toolbar.tools" "workspacename, iconbar, clock, iconbar, systemtray"
set_init_key "session.screen0.iconbar.mode" "{static groups} (workspace=[current])"
set_init_key "session.screen0.iconbar.usePixmap" "false"
set_init_key "session.screen0.strftimeFormat" "%a %e %b %H:%M"
set_init_key "session.titlebar.left" ""
set_init_key "session.titlebar.right" "Minimize Maximize Close"
set_init_key "session.screen0.windowPlacement" "CenterPlacement"
set_init_key "session.screen0.workspaces" "4"
set_init_key "session.screen0.workspaceNames" "Aplicaciones,2,3,4,"
set_init_key "session.screen0.focusModel" "ClickFocus"

cat << 'KEYS' > "$HOME/.fluxbox/keys"
OnDesktop Mouse1 :HideMenus
OnDesktop Mouse2 :WorkspaceMenu
OnDesktop Mouse3 :RootMenu

OnTitlebar Mouse1 :MacroCmd {Focus} {Raise} {ActivateTab}
OnTitlebar Move1 :StartMoving
OnTitlebar Double Mouse1 :Maximize
OnTitlebar Mouse3 :WindowMenu

OnWindow Mod1 Mouse1 :MacroCmd {Raise} {Focus} {StartMoving}
OnWindow Mod1 Mouse3 :MacroCmd {Raise} {Focus} {StartResizing NearestCorner}

OnToolbar Mouse1 :Exec rofi -show drun -theme ~/.config/rofi/slingshot.rasi

Mod4 :Exec rofi -show drun -theme ~/.config/rofi/slingshot.rasi
Mod1 space :Exec rofi -show drun -theme ~/.config/rofi/slingshot.rasi
Mod4 Return :Exec xfce4-terminal
Mod4 t :Exec xfce4-terminal
Mod4 e :Exec pcmanfm
Mod4 q :Close
Mod1 F4 :Close
Mod4 Up :Maximize
Mod4 Down :Minimize
Mod4 Left :MacroCmd {ResizeTo 50% 100%} {MoveTo 00 00 TopLeft}
Mod4 Right :MacroCmd {ResizeTo 50% 100%} {MoveTo 00 00 TopRight}
Mod1 Tab :NextWindow {groups} (workspace=[current])
Mod1 Shift Tab :PrevWindow {groups} (workspace=[current])
KEYS

cat << MENU > "$HOME/.fluxbox/menu"
[begin] (WhiteSur Termux)
      [exec] (Aplicaciones) {rofi -show drun -theme $HOME/.config/rofi/slingshot.rasi}
      [exec] (Terminal) {xfce4-terminal}
      [exec] (Archivos) {pcmanfm}
      [exec] (Monitor Htop) {xfce4-terminal -e htop}
      [separator]
      [reconfig] (Recargar configuración)
      [restart] (Reiniciar Fluxbox)
      [exit] (Salir del escritorio)
[end]
MENU
echo -e "  ${GREEN}[OK]${NC} Fluxbox configurado."
echo ""

# -----------------------------------------------------------------
# PASO 7: Estilizar xfce4-terminal y GTK WhiteSur-Dark
# -----------------------------------------------------------------
echo -e "${BOLD}[7/8] Aplicando tema oscuro en xfce4-terminal y GTK...${NC}"
mkdir -p "$HOME/.config/xfce4/terminal" "$HOME/.config/gtk-3.0"

cat << 'TERM' > "$HOME/.config/xfce4/terminal/terminalrc"
[Configuration]
FontName=Fira Code 10
MiscAlwaysShowTabs=FALSE
MiscBell=FALSE
MiscBordersDefault=TRUE
MiscCursorBlinks=FALSE
MiscCursorShape=TERMINAL_CURSOR_SHAPE_BLOCK
MiscDefaultGeometry=85x24
MiscMenubarDefault=FALSE
MiscToolbarDefault=FALSE
ColorForeground=#f5f5f7
ColorBackground=#1c1c1e
ColorCursor=#0a84ff
ColorPalette=#1c1c1e;#ff453a;#32d74b;#ffd60a;#0a84ff;#bf5af2;#64d2ff;#e5e5ea;#48484a;#ff6961;#5de272;#ffe14d;#409cff;#da8fff;#8ce0ff;#ffffff
ScrollingLines=5000
ScrollingBar=TERMINAL_SCROLLBAR_NONE
TERM

cat << 'GTK3' > "$HOME/.config/gtk-3.0/settings.ini"
[Settings]
gtk-theme-name=WhiteSur-Dark
gtk-icon-theme-name=WhiteSur
gtk-font-name=Inter 10
gtk-application-prefer-dark-theme=1
GTK3

cat << 'GTK2' > "$HOME/.gtkrc-2.0"
gtk-theme-name="WhiteSur-Dark"
gtk-icon-theme-name="WhiteSur"
gtk-font-name="Inter 10"
GTK2
echo -e "  ${GREEN}[OK]${NC} Terminal y temas GTK configurados."
echo ""

# -----------------------------------------------------------------
# PASO 8: Crear lanzadores para Termux:X11 y TigerVNC
# -----------------------------------------------------------------
echo -e "${BOLD}[8/8] Creando comandos de inicio 'iniciar-x11' e 'iniciar-vnc'...${NC}"
mkdir -p "$HOME/.vnc"

cat << 'VNC_START' > "$HOME/.vnc/xstartup"
#!/data/data/com.termux/files/usr/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
if [ -f "$HOME/.fluxbox/backgrounds/wallpaper.jpg" ] && command -v feh >/dev/null 2>&1; then
  feh --bg-fill "$HOME/.fluxbox/backgrounds/wallpaper.jpg" &
else
  xsetroot -solid "#1e2736" &
fi
(sleep 1 && tint2) &
(sleep 1 && tint2 -c "$HOME/.config/tint2/stats.tint2rc") &
exec dbus-launch --exit-with-session startfluxbox
VNC_START
chmod +x "$HOME/.vnc/xstartup"

cat << 'BIN_X11' > "$PREFIX/bin/iniciar-x11"
#!/data/data/com.termux/files/usr/bin/bash
pkill -f "termux.x11" 2>/dev/null || true
export DISPLAY=:0
termux-x11 :0 -ac &
sleep 2
if [ -f "$HOME/.fluxbox/backgrounds/wallpaper.jpg" ] && command -v feh >/dev/null 2>&1; then
  feh --bg-fill "$HOME/.fluxbox/backgrounds/wallpaper.jpg" &
else
  xsetroot -solid "#1e2736" &
fi
(sleep 1 && tint2) &
(sleep 1 && tint2 -c "$HOME/.config/tint2/stats.tint2rc") &
dbus-launch --exit-with-session startfluxbox &
echo "Escritorio iniciado en Termux:X11 (:0). Abre la app Termux:X11 en Android."
BIN_X11
chmod +x "$PREFIX/bin/iniciar-x11"

cat << 'BIN_VNC' > "$PREFIX/bin/iniciar-vnc"
#!/data/data/com.termux/files/usr/bin/bash
if [ ! -f "$HOME/.vnc/passwd" ]; then
  echo "Configura una contraseña para acceso remoto VNC:"
  vncpasswd
fi
vncserver -kill :1 2>/dev/null || true
vncserver :1 -geometry 1280x720 -depth 24 -localhost no
LOCAL_IP=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n 1)
echo "Servidor VNC activo en puerto 5901."
[ -n "$LOCAL_IP" ] && echo "Conéctate desde Remmina (VNC) a: ${LOCAL_IP}:5901"
BIN_VNC
chmod +x "$PREFIX/bin/iniciar-vnc"

echo -e "  ${GREEN}[OK]${NC} Comandos 'iniciar-x11' e 'iniciar-vnc' listos."
echo ""
echo -e "${CYAN}=================================================================${NC}"
echo -e "${GREEN}${BOLD}  ¡ENTORNO WHITESUR DARK CONFIGURADO EN TERMUX!${NC}"
echo ""
echo -e "  ${BOLD}Modos de ejecución disponibles:${NC}"
echo -e "   1. Pantalla local en el teléfono: ejecuta ${GREEN}iniciar-x11${NC}"
echo -e "      (Requiere tener instalada la app Termux:X11 en Android)"
echo -e "   2. Acceso remoto desde tu PC:     ejecuta ${GREEN}iniciar-vnc${NC}"
echo -e "      (Conéctate desde Remmina en modo VNC al puerto 5901)"
echo ""
echo -e "  ${BOLD}by traker${NC} | https://github.com/trakerdev/WindowManager"
echo -e "${CYAN}=================================================================${NC}"
