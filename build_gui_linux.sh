#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

VENV_DIR="$ROOT_DIR/.venv"
VENV_PY="$VENV_DIR/bin/python"

echo "[1/4] Preparing isolated virtual environment..."
if [ ! -x "$VENV_PY" ]; then
  echo "  Creating virtual environment at $VENV_DIR ..."
  python3 -m venv "$VENV_DIR"
else
  echo "  Reusing existing virtual environment: $VENV_DIR"
fi
"$VENV_PY" -m pip install --upgrade pip
"$VENV_PY" -m pip install pyinstaller pyzbar Pillow segno python-docx customtkinter numpy reedsolo

VERSION_SUFFIX=""
if [ -n "${PAPERVAULTQR_VERSION:-}" ]; then
  VERSION_SUFFIX="-${PAPERVAULTQR_VERSION}"
fi
mkdir -p build/pyinstaller
BUNDLE_VERSION="${PAPERVAULTQR_VERSION:-dev}"
printf '%s\n' "$BUNDLE_VERSION" > build/pyinstaller/version.txt

echo "[2/4] Checking system library requirements..."
if ! "$VENV_PY" - <<'PY'
import ctypes.util
import sys

if ctypes.util.find_library("zbar") is None:
    sys.exit(1)
PY
then
  echo "ERROR: libzbar was not found."
  echo "       The Linux build bundles libzbar.so into the executable,"
  echo "       so it is a hard requirement for building."
  echo "       Install it with your package manager:"
  echo "         Debian/Ubuntu: sudo apt-get install libzbar0"
  echo "         Fedora/RHEL:   sudo dnf install zbar"
  echo "         Arch:          sudo pacman -S zbar"
  exit 1
fi

ZBAR_LIB="$(ldconfig -p 2>/dev/null | awk -F' => ' '/libzbar\.so/{lib=$2} END {print lib}')"
if [ -z "$ZBAR_LIB" ]; then
  echo "ERROR: libzbar was detected but its path could not be resolved via ldconfig."
  exit 1
fi
echo "Found libzbar at: $ZBAR_LIB"

echo
echo "[3/4] Building PaperVaultQR GUI..."
mkdir -p release build/pyinstaller

"$VENV_PY" -m PyInstaller --onefile --windowed --clean \
  --name "PaperVaultQR-GUI${VERSION_SUFFIX}" \
  --distpath release \
  --workpath build/pyinstaller \
  --specpath build/pyinstaller \
  --collect-all customtkinter \
  --add-binary "$ZBAR_LIB:." \
  --runtime-hook "$ROOT_DIR/pyzbar_linux_runtime_hook.py" \
  --add-data "$ROOT_DIR/build/pyinstaller/version.txt:." \
  --add-data "$ROOT_DIR/src/i18n/locales:i18n/locales" \
  --add-data "$ROOT_DIR/src/icon:icon" \
  "$ROOT_DIR/src/gui.py"

echo
echo "[4/4] Finalizing build..."
if [ -f "release/PaperVaultQR-GUI${VERSION_SUFFIX}" ]; then
  echo "========================================================"
  echo "SUCCESS! Built: release/PaperVaultQR-GUI${VERSION_SUFFIX}"
  echo "========================================================"
else
  echo "ERROR: Build failed. Check the logs above."
  exit 1
fi
