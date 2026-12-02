#!/usr/bin/env bash
set -e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

clear
echo -e "${CYAN}=================================================================${NC}"
echo -e "${BOLD}  DESINSTALADOR DE WINDOWMANAGER WHITESUR DARK (DEBIAN / TERMUX)${NC}"
echo -e "${CYAN}=================================================================${NC}"
echo -e "  Este asistente eliminará las configuraciones visuales, temas,"
echo -e "  iconos, fondos de pantalla y lanzadores creados por el proyecto."
echo -e "  ${BOLD}by traker${NC} | https://github.com/trakerdev/WindowManager"
echo -e "${CYAN}=================================================================${NC}"
echo ""

read -rp "¿Deseas continuar con la desinstalación? [s/N]: " CONFIRM
if [[ ! "$CONFIRM" =~ ^[sSyY]$ ]]; then
  echo "Operación cancelada."
  exit 0
fi

# Detectar entorno (Termux vs Debian/Linux)
if [ -n "$TERMUX_VERSION" ] || [ -d "/data/data/com.termux" ]; then
  echo -e "\n${YELLOW}[TERMUX] Deteniendo sesiones gráficas activas...${NC}"
  vncserver -kill :1 2>/dev/null || true
  pkill -f "termux.x11" 2>/dev/null || true
  pkill -f "fluxbox" 2>/dev/null || true
  pkill -f "tint2" 2>/dev/null || true

  echo -e "${YELLOW}[TERMUX] Eliminando lanzadores, wrappers y configuraciones...${NC}"
  rm -f "$PREFIX/bin/iniciar-x11" "$PREFIX/bin/iniciar-vnc" "$PREFIX/bin/getent" "$PREFIX/bin/sudo"
  rm -rf "$HOME/.fluxbox" "$HOME/.vnc" "$HOME/.config/tint2" "$HOME/.config/rofi" "$HOME/.config/xfce4/terminal"
  rm -rf "$HOME/.themes/WhiteSur"* "$HOME/.icons/WhiteSur"*
  rm -f "$HOME/.gtkrc-2.0" "$HOME/.config/gtk-3.0/settings.ini"

  read -rp "¿Deseas desinstalar también los paquetes gráficos (fluxbox, tigervnc, tint2, rofi, feh, pcmanfm)? [s/N]: " UNINSTALL_PKGS
  if [[ "$UNINSTALL_PKGS" =~ ^[sSyY]$ ]]; then
    pkg uninstall -y fluxbox tigervnc termux-x11-nightly tint2 rofi feh pcmanfm xfce4-terminal || true
    pkg autoclean || true
  fi
else
  if [ "$(id -u)" -eq 0 ]; then
    echo -e "${YELLOW}[!] ERROR: Ejecuta este script con tu usuario normal (sin sudo).${NC}"
    exit 1
  fi

  echo -e "\n${YELLOW}[DEBIAN] Deteniendo procesos gráficos y limpiando configuraciones...${NC}"
  pkill -f "tint2" 2>/dev/null || true
  pkill -f "psensor" 2>/dev/null || true

  rm -rf "$HOME/.fluxbox" "$HOME/.config/tint2" "$HOME/.config/rofi" "$HOME/.config/xfce4/terminal" "$HOME/.psensor"
  rm -rf "$HOME/.themes/WhiteSur"* "$HOME/.icons/WhiteSur"*
  rm -f "$HOME/.xsession" "$HOME/.Xresources" "$HOME/.gtkrc-2.0" "$HOME/.config/gtk-3.0/settings.ini"

  read -rp "¿Deseas detener y desinstalar también xRDP y los paquetes de escritorio (fluxbox, tint2, rofi, feh, psensor)? [s/N]: " UNINSTALL_PKGS
  if [[ "$UNINSTALL_PKGS" =~ ^[sSyY]$ ]]; then
    sudo systemctl disable --now xrdp 2>/dev/null || true
    sudo apt purge -y fluxbox xrdp tint2 rofi feh psensor lxtask lxappearance || true
    sudo apt autoremove -y || true
  fi
fi

echo ""
echo -e "${GREEN}${BOLD}¡Desinstalación completada correctamente!${NC}"
echo -e "${BOLD}by traker${NC}"
