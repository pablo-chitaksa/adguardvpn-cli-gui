#!/usr/bin/env sh
set -eu

APP_NAME="adguardvpn-cli-gui"
INSTALL_DIR="/usr/local/share/$APP_NAME"
BIN_PATH="/usr/local/bin/$APP_NAME"

info()  { printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }

info "Uninstalling $APP_NAME..."

if [ -f "$BIN_PATH" ]; then
    sudo rm -f "$BIN_PATH"
    info "Removed launcher: $BIN_PATH"
else
    warn "Launcher not found at $BIN_PATH (already removed?)"
fi

if [ -d "$INSTALL_DIR" ]; then
    sudo rm -rf "$INSTALL_DIR"
    info "Removed application files: $INSTALL_DIR"
else
    warn "Application directory not found at $INSTALL_DIR (already removed?)"
fi

info "Uninstallation complete."