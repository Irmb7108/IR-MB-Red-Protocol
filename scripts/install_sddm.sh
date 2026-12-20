#!/usr/bin/env bash

# ============================================================
# IR-MB // RED PROTOCOL
# SDDM Theme Manager
# Version 1.0.0
# ============================================================

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

NAME="IRMB-Red-Protocol"
VERSION="1.0.0"

SOURCE="$ROOT/sddm/$NAME"
SYSTEM_DIR="/usr/share/sddm/themes"
TARGET="$SYSTEM_DIR/$NAME"

RED='\033[1;31m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

FILES=(
  "Main.qml"
  "metadata.desktop"
  "theme.conf"
  "images/arch-red.svg"
)

SANDBOX=""
SYSTEM_STAGE=""

success() {
  printf '%b[OK]%b %s\n' "$GREEN" "$RESET" "$1"
}

warning() {
  printf '%b[WARN]%b %s\n' "$YELLOW" "$RESET" "$1"
}

fail() {
  printf '%b[FAIL]%b %s\n' "$RED" "$RESET" "$1" >&2
  exit 1
}

section() {
  echo
  printf '%b━━ %s ━━%b\n' "$CYAN" "$1" "$RESET"
  echo
}

cleanup() {

  if [[ -n "$SANDBOX" && -d "$SANDBOX" ]]; then
    rm -rf -- "$SANDBOX"
  fi

  if [[ "$SYSTEM_STAGE" == "$SYSTEM_DIR"/.irmb-stage-* ]]; then

    if [[ -d "$SYSTEM_STAGE" ]]; then
      sudo rm -rf -- "$SYSTEM_STAGE"
    fi

  fi
}

trap cleanup EXIT

banner() {

  echo
  echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo " IR-MB // RED PROTOCOL"
  echo " SDDM THEME MANAGER"
  echo " V$VERSION"
  echo -e "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo

  echo "Hello, friend."
}

validate_source() {

  section "VALIDATING SDDM THEME"

  if [[ ! -d "$SOURCE" || -L "$SOURCE" ]]; then
    fail "Invalid SDDM source directory."
  fi

  if [[ -L "$SOURCE/images" ]]; then
    fail "Unexpected images directory symlink."
  fi

  for file in "${FILES[@]}"; do

    if [[ ! -s "$SOURCE/$file" || -L "$SOURCE/$file" ]]; then
      fail "Missing or invalid file: $file"
    fi

    success "$file"

  done

  grep -Fxq "Theme-Id=$NAME" \
    "$SOURCE/metadata.desktop" ||
    fail "Unexpected theme identifier."

  grep -Fxq "MainScript=Main.qml" \
    "$SOURCE/metadata.desktop" ||
    fail "Unexpected main script."

  grep -Fxq "QtVersion=6" \
    "$SOURCE/metadata.desktop" ||
    fail "Expected a Qt 6 theme."

  success "Theme identifier verified."
  success "Qt 6 metadata verified."
}

check_dependencies() {

  section "SYSTEM DEPENDENCIES"

  if command -v sddm >/dev/null 2>&1; then
    success "SDDM detected."
  else
    warning "SDDM executable not found."
  fi

  if command -v sddm-greeter-qt6 >/dev/null 2>&1; then

    success "SDDM Qt6 Greeter detected."

  else

    warning "SDDM Qt6 Greeter not found."

  fi

  if [[ -d "$SYSTEM_DIR" ]]; then

    success "System theme directory detected."

  else

    warning "System theme directory not found."

  fi

  echo

  echo "Source: $SOURCE"
  echo "Target: $TARGET"

  echo

  if [[ -L "$TARGET" ]]; then

    warning "Target is a symbolic link."

  elif [[ -d "$TARGET" ]]; then

    warning "Theme is already installed."

    if diff -qr "$SOURCE" "$TARGET"; then
      success "Installed theme matches source."
    else
      warning "Differences or comparison errors detected."
    fi

  elif [[ -e "$TARGET" ]]; then

    warning "Unexpected existing target."

  else

    success "Installation target available."

  fi
}

preview_theme() {

  validate_source

  section "SDDM THEME PREVIEW"

  if ! command -v sddm-greeter-qt6 >/dev/null 2>&1; then
    fail "sddm-greeter-qt6 is required."
  fi

  echo "Launching SDDM test mode."
  echo "Do not enter real passwords."
  echo "Press Alt+F4 to close the preview."
  echo

  sddm-greeter-qt6 \
    --test-mode \
    --theme "$SOURCE"
}

verify_files() {

  local destination="$1"

  for file in "${FILES[@]}"; do

    if ! cmp -s \
      "$SOURCE/$file" \
      "$destination/$file"; then

      fail "Verification failed: $file"

    fi

    success "Verified: $file"

  done
}

install_theme() {

  validate_source

  section "SYSTEM INSTALLATION"

  if ! command -v sddm >/dev/null 2>&1; then
    fail "SDDM is not installed."
  fi

  if [[ ! -d "$SYSTEM_DIR" || -L "$SYSTEM_DIR" ]]; then
    fail "Invalid system theme directory."
  fi

  if [[ -e "$TARGET" || -L "$TARGET" ]]; then

    warning "Theme already exists."
    warning "Existing installation will not be overwritten."

    return 0

  fi

  if ! command -v sudo >/dev/null 2>&1; then
    fail "sudo is required for system installation."
  fi

  echo "Theme:       $NAME"
  echo "Destination: $TARGET"

  echo
  echo "Only theme files will be installed."
  echo "SDDM configuration will not be modified."
  echo "SDDM will not be restarted."
  echo "The theme will not be activated automatically."
  echo

  read -rp "Install SDDM theme? [y/N]: " answer

  if [[ ! "$answer" =~ ^[Yy]$ ]]; then

    echo "Installation cancelled."
    return 0

  fi

  sudo -v

  SYSTEM_STAGE="$(
    sudo mktemp -d "$SYSTEM_DIR/.irmb-stage-XXXXXXXX"
  )"

  sudo mkdir -m 0755 -- "$SYSTEM_STAGE/images"

  for file in "${FILES[@]}"; do

    sudo tee "$SYSTEM_STAGE/$file" \
      <"$SOURCE/$file" >/dev/null

    sudo chmod 0644 "$SYSTEM_STAGE/$file"

    success "Staged: $file"

  done

  sudo chmod 0755 "$SYSTEM_STAGE"

  verify_files "$SYSTEM_STAGE"

  if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    fail "Target appeared during installation."
  fi

  sudo mv -Tn -- "$SYSTEM_STAGE" "$TARGET"

  if [[ -d "$SYSTEM_STAGE" ]]; then
    fail "Destination already exists."
  fi

  SYSTEM_STAGE=""

  verify_files "$TARGET"

  echo

  success "SDDM theme installed successfully."

  echo
  echo "Open KDE System Settings to select the theme."
  echo "Your current login configuration was preserved."
  echo
  echo "Hello, friend."
}

test_installation() {

  validate_source

  section "ISOLATED SDDM INSTALLATION TEST"

  SANDBOX="$(mktemp -d)"

  local destination="$SANDBOX/$NAME"

  mkdir -p "$destination/images"

  for file in "${FILES[@]}"; do

    install -m 0644 \
      "$SOURCE/$file" \
      "$destination/$file"

    success "Test installation: $file"

  done

  section "VERIFYING TEST FILES"

  verify_files "$destination"

  section "CHECKING FILE PERMISSIONS"

  for file in "${FILES[@]}"; do

    mode="$(stat -c '%a' "$destination/$file")"

    if [[ "$mode" != "644" ]]; then
      fail "Unexpected permissions: $file"
    fi

    success "$file: $mode"

  done

  rm -rf -- "$SANDBOX"

  SANDBOX=""

  section "SDDM TEST REPORT"

  success "Source validation passed."
  success "Isolated file installation passed."
  success "File integrity verified."
  success "File permissions verified."
  success "Temporary directory removed."
  success "System SDDM installation unchanged."

  echo
  echo "No administrator privileges were used."
  echo "No login configuration was modified."
  echo "SDDM was not restarted."
  echo
  echo "Hello, friend."
}

if ((EUID == 0)); then
  fail "Run this manager as a normal user."
fi

banner

case "${1:-check}" in

check)

  validate_source
  check_dependencies
  ;;

preview)

  preview_theme
  ;;

install)

  install_theme
  ;;

test)

  test_installation
  ;;

*)

  echo "Usage:"
  echo
  echo "  $0 check"
  echo "  $0 preview"
  echo "  $0 install"
  echo "  $0 test"

  exit 1
  ;;

esac
