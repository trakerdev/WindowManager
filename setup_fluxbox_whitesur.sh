#!/usr/bin/env bash
set -e

# Colores para salida limpia en terminal
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

REPO_RAW_URL="https://raw.githubusercontent.com/trakerdev/WindowManager/main"

if [ "$(id -u)" -eq 0 ]; then
  echo -e "${YELLOW}[!] ERROR: Ejecuta este script con tu usuario normal (sin sudo).${NC}"
  echo "    El script solicitará privilegios sudo únicamente cuando sea necesario."
  exit 1
fi

clear
echo -e "${CYAN}=================================================================${NC}"
echo -e "${BOLD}  INSTALADOR Y CONFIGURADOR DE ESCRITORIO REMOTO WHITESUR DARK${NC}"
echo -e "${CYAN}=================================================================${NC}"
echo -e "  Este asistente validará e instalará un entorno gráfico ligero"
echo -e "  y moderno optimizado para acceso remoto (xRDP) en Debian / ARM64."
echo ""
echo -e "${BOLD}  Componentes y créditos de software incluido:${NC}"
echo -e "   • ${BLUE}Fluxbox${NC}              - Gestor de ventanas ultraligero (fluxbox.org)"
echo -e "   • ${BLUE}xRDP${NC}                 - Servidor de escritorio remoto RDP (neutrinolabs)"
echo -e "   • ${BLUE}WhiteSur GTK & Icons${NC} - Tema e iconos estilo macOS por vinceliuice"
echo -e "   • ${BLUE}Tint2 Dock & Stats${NC}   - Dock compacto adaptable al contenido y stats en vivo"
echo -e "   • ${BLUE}Rofi${NC}                 - Lanzador rápido de aplicaciones (Dave Davenport)"
echo -e "   • ${BLUE}XFCE4 Terminal${NC}       - Emulador de terminal estilizado (XFCE Team)"
echo -e "   • ${BLUE}PCManFM & LXTask${NC}     - Gestor de archivos y monitor de procesos (LXDE)"
echo -e "   • ${BLUE}Psensor${NC}              - Monitor térmico en bandeja del sistema (Jean-Philippe Orsini)"
echo -e "   • ${BLUE}Feh${NC}                  - Gestor ligero de fondo de pantalla (Tom Gilbert)"
echo -e "   • ${BLUE}Inter & Fira Code${NC}    - Tipografías de interfaz y código (Rasmus Andersson / Tonsky)"
echo -e "   • ${BLUE}DMZ-Black${NC}            - Tema de cursores X11 (Jakub Steiner)"
echo ""
echo -e "${CYAN}-----------------------------------------------------------------${NC}"
echo -e "  ${BOLD}by traker${NC} | https://github.com/trakerdev/WindowManager"
echo -e "${CYAN}=================================================================${NC}"
echo ""
sleep 2

# -----------------------------------------------------------------
# PASO 1: Validación e instalación de paquetes del sistema
# -----------------------------------------------------------------
echo -e "${BOLD}[1/9] Validando paquetes base y herramientas en Debian...${NC}"
REQUIRED_PKGS=(
  fluxbox xrdp git sassc libglib2.0-dev-bin
  gtk2-engines-murrine gtk2-engines-pixbuf dmz-cursor-theme
  fonts-inter fonts-firacode tint2 rofi xfce4-terminal
  pcmanfm htop psensor lxtask lxappearance feh curl
  dbus-x11 x11-xserver-utils
)

MISSING_PKGS=()
for pkg in "${REQUIRED_PKGS[@]}"; do
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    echo -e "  ${GREEN}[OK]${NC} $pkg ya está instalado."
  else
    echo -e "  ${YELLOW}[FALTA]${NC} $pkg será instalado."
    MISSING_PKGS+=("$pkg")
  fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
  echo -e "  -> Instalando ${#MISSING_PKGS[@]} paquetes faltantes..."
  sudo apt update
  sudo apt install -y "${MISSING_PKGS[@]}"
else
  echo -e "  ${GREEN}-> Todos los paquetes necesarios ya estaban instalados.${NC}"
fi
echo ""

# -----------------------------------------------------------------
# PASO 2: Validación y configuración de xRDP y servidor X11
# -----------------------------------------------------------------
echo -e "${BOLD}[2/9] Validando configuración de xRDP y permisos gráficos X11...${NC}"
if [ -f "$HOME/.xsession" ] && grep -q "exec startfluxbox" "$HOME/.xsession"; then
  echo -e "  ${GREEN}[OK]${NC} ~/.xsession ya apunta a startfluxbox."
else
  echo -e "  ${YELLOW}[CONFIG]${NC} Creando ~/.xsession con startfluxbox..."
  echo "exec startfluxbox" > "$HOME/.xsession"
  chmod +x "$HOME/.xsession"
fi

if [ -f /etc/X11/Xwrapper.config ] && grep -q "allowed_users=anybody" /etc/X11/Xwrapper.config; then
  echo -e "  ${GREEN}[OK]${NC} Xwrapper.config permite sesiones remotas (anybody)."
else
  echo -e "  ${YELLOW}[CONFIG]${NC} Habilitando allowed_users=anybody en Xwrapper.config..."
  if [ -f /etc/X11/Xwrapper.config ]; then
    sudo sed -i 's/allowed_users=console/allowed_users=anybody/' /etc/X11/Xwrapper.config
  else
    echo "allowed_users=anybody" | sudo tee /etc/X11/Xwrapper.config > /dev/null
  fi
fi

if [ -f /etc/xrdp/xrdp.ini ]; then
  echo -e "  ${YELLOW}[CONFIG]${NC} Aplicando ajustes de baja latencia en /etc/xrdp/xrdp.ini..."
  sudo sed -i 's/^max_bpp=.*/max_bpp=24/' /etc/xrdp/xrdp.ini
  sudo sed -i 's/^use_compression=.*/use_compression=yes/' /etc/xrdp/xrdp.ini
  sudo sed -i 's/^tcp_nodelay=.*/tcp_nodelay=true/' /etc/xrdp/xrdp.ini
  sudo sed -i 's/^bitmap_cache=.*/bitmap_cache=true/' /etc/xrdp/xrdp.ini
fi

cat << 'XRES' > "$HOME/.Xresources"
Xcursor.theme: DMZ-Black
Xcursor.size: 24
Xft.dpi: 96
Xft.antialias: 1
Xft.hinting: 1
Xft.hintstyle: hintslight
Xft.rgba: rgb
XRES
echo -e "  ${GREEN}[OK]${NC} ~/.Xresources actualizado (cursor DMZ-Black y DPI 96)."
echo ""

# -----------------------------------------------------------------
# PASO 3: Validación e instalación de WhiteSur GTK & Icon Theme + Wallpaper
# -----------------------------------------------------------------
echo -e "${BOLD}[3/9] Validando temas oficiales WhiteSur Dark, Iconos y Wallpaper...${NC}"
mkdir -p "$HOME/.themes" "$HOME/.icons" "$HOME/.fluxbox/backgrounds"

if [ -d "$HOME/.themes/WhiteSur-Dark" ]; then
  echo -e "  ${GREEN}[OK]${NC} Tema GTK WhiteSur-Dark ya existe en ~/.themes/."
else
  echo -e "  ${YELLOW}[INSTALANDO]${NC} Descargando e instalando WhiteSur-gtk-theme (Dark)..."
  mkdir -p /tmp/whitesur-build
  git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/whitesur-build/WhiteSur-gtk-theme
  /tmp/whitesur-build/WhiteSur-gtk-theme/install.sh -d "$HOME/.themes" -c Dark -t blue -N glassy --round
fi

if [ -d "$HOME/.icons/WhiteSur" ]; then
  echo -e "  ${GREEN}[OK]${NC} Tema de iconos WhiteSur ya existe en ~/.icons/."
else
  echo -e "  ${YELLOW}[INSTALANDO]${NC} Descargando e instalando WhiteSur-icon-theme..."
  mkdir -p /tmp/whitesur-build
  git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/whitesur-build/WhiteSur-icon-theme
  /tmp/whitesur-build/WhiteSur-icon-theme/install.sh -d "$HOME/.icons" -t default
fi
rm -rf /tmp/whitesur-build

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
# PASO 4: Creación del estilo Fluxbox WhiteSurDark y botones XPM
# -----------------------------------------------------------------
echo -e "${BOLD}[4/9] Validando y generando estilo Fluxbox 'WhiteSurDark' y botones...${NC}"
mkdir -p "$HOME/.fluxbox/styles/WhiteSurDark/pixmaps"
[ -f "$HOME/.fluxbox/init" ] && cp "$HOME/.fluxbox/init" "$HOME/.fluxbox/init.bak.$(date +%s)"
[ ! -f "$HOME/.fluxbox/init" ] && (cp /etc/X11/fluxbox/init "$HOME/.fluxbox/init" 2>/dev/null || touch "$HOME/.fluxbox/init")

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
echo -e "  ${GREEN}[OK]${NC} Tema WhiteSurDark y botones circulares 24x24px generados."
echo ""

# -----------------------------------------------------------------
# PASO 5: Configuración de Rofi (Slingshot Dark)
# -----------------------------------------------------------------
echo -e "${BOLD}[5/9] Configurando lanzador Rofi estilo Slingshot Dark...${NC}"
mkdir -p "$HOME/.config/rofi"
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
    width: 560px;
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
    margin: 0px 90px;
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
    size: 42px;
    horizontal-align: 0.5;
}

element-text {
    horizontal-align: 0.5;
    text-color: inherit;
    font: "Inter 9";
}
ROFI
echo -e "  ${GREEN}[OK]${NC} Configuración de Rofi guardada en ~/.config/rofi/slingshot.rasi."
echo ""

# -----------------------------------------------------------------
# PASO 6: Configuración de ~/.fluxbox/init, menú y teclas
# -----------------------------------------------------------------
echo -e "${BOLD}[6/9] Aplicando parámetros en ~/.fluxbox/init, menú y atajos...${NC}"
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
set_init_key "session.screen0.edgeSnapThreshold" "10"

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
Mod4 1 :Workspace 1
Mod4 2 :Workspace 2
Mod4 3 :Workspace 3
Mod4 4 :Workspace 4
Control Mod1 Left :PrevWorkspace
Control Mod1 Right :NextWorkspace
KEYS

cat << MENU > "$HOME/.fluxbox/menu"
[begin] (WhiteSur Desktop)
      [exec] (Aplicaciones) {rofi -show drun -theme $HOME/.config/rofi/slingshot.rasi}
      [exec] (Terminal) {xfce4-terminal}
      [exec] (Archivos) {pcmanfm}
      [separator]
      [submenu] (Sistema)
            [exec] (Monitor de procesos) {lxtask}
            [exec] (Monitor Htop) {xfce4-terminal -e htop}
            [exec] (Apariencia GTK) {lxappearance}
            [reconfig] (Recargar configuración)
            [restart] (Reiniciar Fluxbox)
      [end]
      [exit] (Cerrar sesión)
[end]
MENU
echo -e "  ${GREEN}[OK]${NC} Barra superior arriba (TopCenter), detrás al maximizar sin ocultar ventanas."
echo ""

# -----------------------------------------------------------------
# PASO 7: Configuración de XFCE4-Terminal
# -----------------------------------------------------------------
echo -e "${BOLD}[7/9] Estilizando xfce4-terminal con paleta WhiteSur Dark...${NC}"
mkdir -p "$HOME/.config/xfce4/terminal"
cat << 'TERM' > "$HOME/.config/xfce4/terminal/terminalrc"
[Configuration]
FontName=Fira Code 10
MiscAlwaysShowTabs=FALSE
MiscBell=FALSE
MiscBordersDefault=TRUE
MiscCursorBlinks=FALSE
MiscCursorShape=TERMINAL_CURSOR_SHAPE_BLOCK
MiscDefaultGeometry=90x26
MiscInheritGeometry=FALSE
MiscMenubarDefault=FALSE
MiscMouseAutohide=FALSE
MiscToolbarDefault=FALSE
MiscConfirmClose=TRUE
MiscCycleTabs=TRUE
MiscTabCloseButtons=TRUE
MiscTabCloseMiddleClick=TRUE
MiscTabPosition=GTK_POS_TOP
MiscHighlightUrls=TRUE
ColorForeground=#f5f5f7
ColorBackground=#1c1c1e
ColorCursor=#0a84ff
ColorPalette=#1c1c1e;#ff453a;#32d74b;#ffd60a;#0a84ff;#bf5af2;#64d2ff;#e5e5ea;#48484a;#ff6961;#5de272;#ffe14d;#409cff;#da8fff;#8ce0ff;#ffffff
ScrollingLines=5000
ScrollingBar=TERMINAL_SCROLLBAR_NONE
TERM
echo -e "  ${GREEN}[OK]${NC} Terminal configurada con tipografía Fira Code y tema oscuro."
echo ""

# -----------------------------------------------------------------
# PASO 8: Configuración de Tint2 Dock (compacto al contenido + apps abiertas), Stats, GTK y Psensor
# -----------------------------------------------------------------
echo -e "${BOLD}[8/9] Configurando dock inferior Tint2 (compacto LST), stats superiores, GTK y Psensor...${NC}"
mkdir -p "$HOME/.config/tint2"

# Dock inferior compacto: se ajusta automáticamente al ancho de los iconos anclados + ventanas abiertas
cat << 'TINT2' > "$HOME/.config/tint2/tint2rc"
# Fondo 1: Dock oscuro redondeado estilo WhiteSur Dark
rounded = 12
border_width = 1
border_sides = TBLR
background_color = #1c1c1e 92
border_color = #3a3a3c 100

# Fondo 2: Icono activo / hover
rounded = 8
border_width = 0
background_color = #ffffff 22
border_color = #000000 0

# Fondo 3: Ventana minimizada (indicador inferior azul)
rounded = 8
border_width = 1
border_sides = B
background_color = #ffffff 8
border_color = #0a84ff 100

# Panel inferior centrado y compacto (autoadaptable al contenido, sin ocupar 100%)
panel_items = LST
panel_size = 0 54
panel_shrink = 1
panel_margin = 0 8
panel_padding = 8 6 8
panel_background_id = 1
wm_menu = 0
panel_dock = 1
panel_position = bottom center horizontal
panel_layer = bottom
panel_monitor = all
strut_policy = none

# Separador sutil entre apps ancladas y ventanas abiertas
separator = new
separator_background_id = 0
separator_color = #3a3a3c 100
separator_style = line
separator_size = 1
separator_padding = 6 8

# Lanzadores anclados
launcher_padding = 4 2 6
launcher_background_id = 0
launcher_icon_background_id = 2
launcher_icon_size = 38
launcher_icon_asb = 100 0 0
launcher_icon_theme = WhiteSur
launcher_item_app = /usr/share/applications/xfce4-terminal.desktop
launcher_item_app = /usr/share/applications/pcmanfm.desktop
launcher_item_app = /usr/share/applications/lxtask.desktop

# Barra de ventanas abiertas y minimizadas (compacta, solo iconos)
taskbar_mode = single_desktop
taskbar_distribute_size = 0
taskbar_padding = 2 0 4
taskbar_background_id = 0
taskbar_active_background_id = 0
task_icon = 1
task_text = 0
task_centered = 1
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

# Script ligero de stats en vivo (CPU, RAM, Temperatura) para la barra superior
cat << 'STATS_SH' > "$HOME/.fluxbox/sys_stats.sh"
#!/usr/bin/env bash
TEMP_RAW=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0)
TEMP=$((TEMP_RAW / 1000))
MEM=$(free -m | awk '/Mem:/ {printf "%d/%dMB", $3, $2}')
CPU=$(awk '{u=$2+$4; t=$2+$4+$5; if (NR==1){u1=u; t1=t;} else printf "%.0f%%", ($2+$4-u1)*100/(t-t1);}' <(grep 'cpu ' /proc/stat) <(sleep 0.3; grep 'cpu ' /proc/stat))
if [ "$TEMP" -gt 0 ]; then
  echo "CPU ${CPU} | RAM ${MEM} | ${TEMP}°C"
else
  echo "CPU ${CPU} | RAM ${MEM}"
fi
STATS_SH
chmod +x "$HOME/.fluxbox/sys_stats.sh"

# Mini-panel superior derecho transparente con métricas del sistema (detrás al maximizar)
cat << 'STATS_RC' > "$HOME/.config/tint2/stats.tint2rc"
rounded = 0
border_width = 0
background_color = #1c1c1e 0
border_color = #000000 0

panel_items = E
panel_size = 0 28
panel_shrink = 1
panel_margin = 34 0
panel_padding = 4 0 4
panel_background_id = 1
wm_menu = 0
panel_dock = 0
panel_position = top right horizontal
panel_layer = bottom
panel_monitor = all
strut_policy = none

execp = new
execp_command = ~/.fluxbox/sys_stats.sh
execp_interval = 3
execp_has_icon = 0
execp_cache_icon = 0
execp_continuous = 0
execp_markup = 0
execp_lclick_command = xfce4-terminal -e htop
execp_font = Inter 9
execp_font_color = #e5e5ea 100
execp_padding = 4 0
execp_background_id = 0
execp_centered = 0
STATS_RC

mkdir -p "$HOME/.config/gtk-3.0"
cat << 'GTK3' > "$HOME/.config/gtk-3.0/settings.ini"
[Settings]
gtk-theme-name=WhiteSur-Dark
gtk-icon-theme-name=WhiteSur
gtk-font-name=Inter 10
gtk-cursor-theme-name=DMZ-Black
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
GTK3

cat << 'GTK2' > "$HOME/.gtkrc-2.0"
gtk-theme-name="WhiteSur-Dark"
gtk-icon-theme-name="WhiteSur"
gtk-font-name="Inter 10"
gtk-cursor-theme-name="DMZ-Black"
gtk-cursor-theme-size=24
GTK2

mkdir -p "$HOME/.psensor"
cat << 'PSENSOR' > "$HOME/.psensor/psensor.cfg"
[General]
hide_on_startup=1
enable_systray=1
PSENSOR
echo -e "  ${GREEN}[OK]${NC} Dock Tint2 adaptable al contenido, stats en vivo, GTK y Psensor listos."
echo ""

# -----------------------------------------------------------------
# PASO 9: Arranque de sesión y verificación final de servicios
# -----------------------------------------------------------------
echo -e "${BOLD}[9/9] Configurando arranque ~/.fluxbox/startup y validando servicios...${NC}"
cat << 'STARTUP' > "$HOME/.fluxbox/startup"
#!/bin/sh
xrdb -merge "$HOME/.Xresources" &
xsetroot -cursor_name left_ptr &
if [ -f "$HOME/.fluxbox/backgrounds/wallpaper.jpg" ] && command -v feh >/dev/null 2>&1; then
  feh --bg-fill "$HOME/.fluxbox/backgrounds/wallpaper.jpg" &
else
  fbsetroot -solid "#1e2736" &
fi
(sleep 1 && tint2) &
(sleep 1 && tint2 -c "$HOME/.config/tint2/stats.tint2rc") &
(sleep 2 && psensor) &
exec fluxbox
STARTUP
chmod +x "$HOME/.fluxbox/startup"

sudo systemctl enable --now xrdp
sudo systemctl restart xrdp

if systemctl is-active --quiet xrdp; then
  echo -e "  ${GREEN}[ACTIVO]${NC} Servicio xRDP escuchando correctamente en puerto 3389."
else
  echo -e "  ${YELLOW}[AVISO]${NC} Revisa el estado del servicio con: sudo systemctl status xrdp"
fi

killall -USR2 fluxbox 2>/dev/null || true

LOCAL_IP=$(hostname -I | tr " " "\n" | grep -E "^(192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)" | head -n 1)
TAILSCALE_IP=$(command -v tailscale >/dev/null 2>&1 && tailscale ip -4 2>/dev/null || echo "")

echo ""
echo -e "${CYAN}=================================================================${NC}"
echo -e "${GREEN}${BOLD}  ¡INSTALACIÓN Y VALIDACIÓN COMPLETADAS CON ÉXITO!${NC}"
echo -e "  Cierra cualquier sesión RDP abierta y vuelve a conectarte"
echo -e "  para cargar el entorno completo."
echo ""
echo -e "  ${BOLD}Direcciones listas para conectar por RDP (puerto 3389):${NC}"
[ -n "$LOCAL_IP" ] && echo -e "   • Red Local (LAN):  ${GREEN}${LOCAL_IP}:3389${NC}" || echo -e "   • Red Local (LAN):  ${YELLOW}No detectada${NC}"
[ -n "$TAILSCALE_IP" ] && echo -e "   • Tailscale VPN:    ${GREEN}${TAILSCALE_IP}:3389${NC}" || echo -e "   • Tailscale VPN:    ${YELLOW}No activo o no instalado${NC}"
echo ""
echo -e "  ${BOLD}by traker${NC} | https://github.com/trakerdev/WindowManager"
echo -e "${CYAN}=================================================================${NC}"
