#!/usr/bin/env bash
# One-click entry into the project's isolated virtual environment.
#
# NOTE: this script must be SOURCED, because activating a venv changes the
# current shell's environment and a child process cannot do that for you:
#
#   source enter_venv.sh
#   # or:
#   . enter_venv.sh
#
# Run `deactivate` to leave the virtual environment.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$ROOT_DIR/.venv"

if [ ! -x "$VENV_DIR/bin/python" ]; then
  echo "Virtual environment not found. Creating it at $VENV_DIR ..."
  python3 -m venv "$VENV_DIR"
fi

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

echo "Entered virtual environment: $(command -v python)"
echo "Tip: run './build_gui_linux.sh' to install dependencies and build the GUI;"
echo "     run 'deactivate' to exit this environment."
