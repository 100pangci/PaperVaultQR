#!/usr/bin/env bash
# One-click entry into the project's isolated virtual environment.
#
# Run directly — no need to source:
#
#   ./enter_venv.sh
#
# The current terminal drops into a new shell with the venv activated
# (bash via --rcfile, zsh via a temporary ZDOTDIR). Your normal shell
# config is loaded first, then the venv. Run `deactivate` (or `exit`)
# to leave it and return to the original shell.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$ROOT_DIR/.venv"
ACTIVATE="$VENV_DIR/bin/activate"

if [ ! -x "$VENV_DIR/bin/python" ]; then
  echo "Virtual environment not found. Creating it at $VENV_DIR ..."
  python3 -m venv "$VENV_DIR"
fi

echo "Entering virtual environment: $VENV_DIR"
echo "Run 'deactivate' to leave it."

case "$(basename "${SHELL:-bash}")" in
  bash)
    RC_FILE="$(mktemp)"
    printf 'source "$HOME/.bashrc" 2>/dev/null || true\nsource "%s"\n' "$ACTIVATE" > "$RC_FILE"
    exec bash --rcfile "$RC_FILE"
    ;;
  zsh)
    ZDOTDIR_TMP="$(mktemp -d)"
    printf 'source "$HOME/.zshenv" 2>/dev/null || true\nsource "$HOME/.zshrc" 2>/dev/null || true\nsource "%s"\n' "$ACTIVATE" > "$ZDOTDIR_TMP/.zshenv"
    ZDOTDIR="$ZDOTDIR_TMP" exec zsh
    ;;
  *)
    # Uncommon shell: activate the venv and spawn the default shell.
    # `deactivate` may not be available in exotic shells.
    source "$ACTIVATE"
    exec "$SHELL"
    ;;
esac
