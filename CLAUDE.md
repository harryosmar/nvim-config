# CLAUDE.md: nvim-config

Personal Neovim config: kickstart.nvim on Neovim 0.12, plugins through the built-in `vim.pack`.
Used beside Claude Code in tmux, mainly to review what agents changed. Lives at `~/.config/nvim`.

## Layout

| Path | What |
|---|---|
| `init.lua` | the whole config (kickstart's single file, edited in place) |
| `nvim-pack-lock.json` | plugin versions pinned by `vim.pack`. **Tracked on purpose**; kickstart ignores it upstream |
| `install.sh` | bootstrap on a new machine: Neovim 0.12+ check, plugins from the lockfile, Mason tools |
| `lua/custom/plugins/` | extra plugin specs, if any |

## install.sh

```sh
~/.config/nvim/install.sh
```

1. Exits if Neovim is missing or older than 0.12.
2. Warns (doesn't fail) for missing `git`, `rg`, `make`, `node`, `go`.
3. `nvim --headless -c qa`: `vim.pack` installs missing plugins at the lockfile's versions.
4. `nvim --headless -c MasonToolsInstallSync -c qa`: language servers and formatters.

Safe to re-run. When you add a language server or formatter to `init.lua`, re-run it and check
the tool shows up in `~/.local/share/nvim/mason/packages`.

## What's set up, and why

- **Reload agent edits:** `autoread` plus `checktime` on `FocusGained` / `BufEnter` / `CursorHold`.
  `checktime` from an autocommand is postponed until Neovim waits for input, so a headless script
  that reads the buffer straight after the event sees the old text. Test it against a running
  instance (`nvim --listen <sock>`, change the file, `--remote-expr 'execute("doautocmd
  FocusGained")'`, read `getline(1)`).
- **diffview.nvim:** `:DiffviewOpen origin/main...HEAD` to review a branch as one diff.
- **LSP:** `gopls`, `ts_ls`, `pyright` (plus `lua_ls`) in the `servers` table.
- **Format on save:** `goimports`, `prettierd`, `ruff_format`. The timeout is **2 s, not 500 ms**:
  the first save starts prettierd / loads goimports' package cache, and at 500 ms that save skips
  formatting without saying so.

## Working on this repo

- Keep edits to `init.lua` small and commented, so `git merge upstream/master` (kickstart) stays
  easy. `upstream` is kickstart; `origin` is this private repo.
- Verify a change in a real Neovim before committing: `nvim --headless "+checkhealth" +qa` for
  errors; for an LSP or formatter, open a sample file headless and check
  `vim.lsp.get_clients({ bufnr = 0 })` attaches and a save formats it.
- To test from scratch without touching the real setup, point `XDG_CONFIG_HOME`, `XDG_DATA_HOME`,
  `XDG_STATE_HOME`, `XDG_CACHE_HOME` at a temporary folder with a **short path**: Mason fails with
  `ENAMETOOLONG` under long ones.
- After a plugin update (`:lua vim.pack.update()`), commit `nvim-pack-lock.json` with it.
- No tokens, internal hostnames or work-specific paths in this repo.
