#!/usr/bin/env bash
# ============================================================
# IR-MB // RED PROTOCOL
# KDE Plasma 6 Desktop Collection
# Interactive Installer V2.0.0
# ============================================================

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

ENGINE="$ROOT/scripts/installer.py"

RED='\033[1;31m'
CYAN='\033[1;36m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
WHITE='\033[1;37m'
MUTED='\033[0;90m'
RESET='\033[0m'

if ((EUID == 0)); then
  echo "Do not run this installer as root."
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is required."
  exit 1
fi

if [[ ! -f "$ENGINE" ]]; then
  echo "Installer engine not found."
  exit 1
fi

banner() {

  printf '%b' "$RED"

  cat <<'EOF'

    ██╗██████╗       ███╗   ███╗██████╗
    ██║██╔══██╗      ████╗ ████║██╔══██╗
    ██║██████╔╝█████╗██╔████╔██║██████╔╝
    ██║██╔══██╗╚════╝██║╚██╔╝██║██╔══██╗
    ██║██║  ██║      ██║ ╚═╝ ██║██████╔╝
    ╚═╝╚═╝  ╚═╝      ╚═╝     ╚═╝╚═════╝

          R E D   P R O T O C O L

EOF

  printf '%b' "$RESET"

  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "${WHITE} KDE PLASMA 6 DESKTOP COLLECTION${RESET}"
  echo -e "${MUTED} INSTALLER V2.0.0${RESET}"
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"

  echo
  echo -e " ${RED}Hello, friend.${RESET}"
  echo
}

menu() {

  echo -e "${CYAN} INSTALLATION${RESET}"
  echo -e "${MUTED} ──────────────────────────────────────────${RESET}"

  echo -e " ${GREEN}[1]${RESET} Install Desktop Theme"
  echo -e " ${GREEN}[2]${RESET} Install Global Theme"
  echo -e " ${GREEN}[3]${RESET} Install Plasma Style"
  echo -e " ${GREEN}[4]${RESET} Install Color Scheme"

  echo

  echo -e "${CYAN} TOOLS${RESET}"
  echo -e "${MUTED} ──────────────────────────────────────────${RESET}"

  echo -e " ${CYAN}[5]${RESET} Check Dependencies"
  echo -e " ${CYAN}[6]${RESET} Preview Installation"
  echo -e " ${CYAN}[7]${RESET} Rebuild Plasma Style"
  echo -e " ${CYAN}[8]${RESET} Backup Installed Theme Files"
  echo -e " ${CYAN}[9]${RESET} Run Isolated Installation Test"

  echo

  echo -e " ${RED}[0]${RESET} Exit"

  echo
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo
}

confirm_install() {

  local component="$1"

  echo
  echo -e "${YELLOW} Installation preview:${RESET}"

  if ! python3 "$ENGINE" install \
    --component "$component" \
    --dry-run; then

    return 1
  fi

  echo
  echo " Existing installations will be preserved."
  echo " Your active desktop theme will not be changed."
  echo

  read -rp " Continue installation? [y/N]: " answer

  if [[ "$answer" =~ ^[Yy]$ ]]; then

    python3 "$ENGINE" install \
      --component "$component"

  else
    echo
    echo " Installation cancelled."
  fi
}

pause_menu() {

  echo
  read -rp " Press Enter to return to the menu..." _
}

while true; do

  if [[ -t 1 ]]; then
    clear
  fi

  banner
  menu

  read -rp " Select an option: " option

  case "$option" in

  1)
    confirm_install all || echo "Installation failed."
    ;;

  2)
    confirm_install global || echo "Installation failed."
    ;;

  3)
    confirm_install style || echo "Installation failed."
    ;;

  4)
    confirm_install colors || echo "Installation failed."
    ;;

  5)
    python3 "$ENGINE" check || echo "Check failed."
    ;;

  6)
    python3 "$ENGINE" install --dry-run ||
      echo "Preview failed."
    ;;

  7)
    read -rp " Rebuild generated Plasma Style? [y/N]: " answer

    if [[ "$answer" =~ ^[Yy]$ ]]; then
      python3 "$ENGINE" build ||
        echo "Build failed."
    fi
    ;;

  8)
    python3 "$ENGINE" backup ||
      echo "Backup failed."
    ;;

  9)
    python3 "$ENGINE" test ||
      echo "Installation test failed."
    ;;

  0)
    echo
    echo -e "${CYAN} IR-MB // RED PROTOCOL${RESET}"
    echo -e "${RED} Hello, friend.${RESET}"
    echo
    exit 0
    ;;

  *)
    echo -e "${RED} Invalid selection.${RESET}"
    ;;
  esac

  pause_menu

done
