#!/usr/bin/env sh
set -eu

APP_NAME="adguardvpn-cli-gui"
REPO="pablo-chitaksa/adguardvpn-cli-gui"
FILES="main.py utils.py"
INSTALL_DIR="/usr/local/share/$APP_NAME"
BIN_PATH="/usr/local/bin/$APP_NAME"

info()  { printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
error() { printf '\033[1;31m[ERROR]\033[0m %s\n' "$*" >&2; exit 1; }

# --- Pre-flight ---
command -v python3 >/dev/null || error "python3 not found."
command -v curl    >/dev/null || error "curl not found."

python3 -c "import tkinter" 2>/dev/null \
    || error "Tkinter missing. Install it (e.g. 'sudo apt install python3-tk')."

command -v adguardvpn-cli >/dev/null \
    || warn "adguardvpn-cli not in PATH. GUI will not connect until it is installed."

# --- Detect branch (main or master) ---
BRANCH=""
for b in main master; do
    if curl -fsSL "https://raw.githubusercontent.com/$REPO/$b/main.py" -o /dev/null; then
        BRANCH="$b"; break
    fi
done
[ -n "$BRANCH" ] || error "Could not find main.py in 'main' or 'master' branch of $REPO"
info "Using branch: $BRANCH"

# --- Download files to a temp dir first ---
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

for f in $FILES; do
    info "Downloading $f..."
    curl -fsSL "https://raw.githubusercontent.com/$REPO/$BRANCH/$f" -o "$TMP_DIR/$f" \
        || error "Failed to download $f from branch $BRANCH"
    [ -s "$TMP_DIR/$f" ] || error "Downloaded $f is empty"
done

# --- System-wide install (sudo) ---
info "Installing system-wide (sudo required)..."
sudo mkdir -p "$INSTALL_DIR" || error "Cannot create $INSTALL_DIR"
for f in $FILES; do
    sudo cp "$TMP_DIR/$f" "$INSTALL_DIR/$f" || error "Failed to copy $f"
done

sudo tee "$BIN_PATH" >/dev/null <<EOF
#!/bin/sh
exec python3 "$INSTALL_DIR/main.py" "\$@"
EOF
sudo chmod +x "$BIN_PATH" || error "Cannot chmod $BIN_PATH"

info "Installed. Run: $APP_NAME"