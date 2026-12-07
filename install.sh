#!/usr/bin/env bash
# Bootstrap this Neovim config on a new machine (macOS / Linux / WSL). Safe to re-run.
#   git clone git@github.com:harryosmar/nvim-config.git ~/.config/nvim && ~/.config/nvim/install.sh
set -euo pipefail

command -v nvim >/dev/null || { echo "Neovim not found: brew install neovim (0.12+)"; exit 1; }
nvim --headless -c 'if !has("nvim-0.12") | cquit | endif' -c qa ||
  { echo "Neovim 0.12+ required (this config uses the built-in vim.pack)"; exit 1; }

# Not fatal: each one only disables the feature that needs it.
for t in git:plugins rg:"telescope live grep" make:telescope-fzf-native node:"ts_ls, prettierd" go:"gopls, goimports"; do
  command -v "${t%%:*}" >/dev/null || echo "warning: ${t%%:*} not found (needed for ${t#*:})"
done

echo "1/3 plugins, at the versions pinned in nvim-pack-lock.json"
nvim --headless -c qa

echo "2/3 language servers and formatters (Mason)"
nvim --headless -c MasonToolsInstallSync -c qa

echo "3/3 tmux and WezTerm config: symlinks into extras/ (an existing file is kept as <file>.bak)"
here="$(cd "$(dirname "$0")" && pwd)"
link() { # link <repo file> <home file>
  [ "$(readlink "$2" || true)" = "$1" ] && return 0
  if [ -e "$2" ] || [ -L "$2" ]; then mv "$2" "$2.bak"; fi # ponytail: overwrites an older .bak
  ln -s "$1" "$2" && echo "  $2 -> $1"
}
link "$here/extras/tmux.conf" ~/.tmux.conf
link "$here/extras/wezterm.lua" ~/.wezterm.lua

echo "done. Open nvim; :checkhealth if something looks off."
