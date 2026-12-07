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
| `extras/` | `tmux.conf` and `wezterm.lua`; `install.sh` symlinks them to `~/.tmux.conf` and `~/.wezterm.lua` |

## install.sh

```sh
~/.config/nvim/install.sh
```

1. Exits if Neovim is missing or older than 0.12.
2. Warns (doesn't fail) for missing `git`, `rg`, `make`, `node`, `go`.
3. `nvim --headless -c qa`: `vim.pack` installs missing plugins at the lockfile's versions.
4. `nvim --headless -c MasonToolsInstallSync -c qa`: language servers and formatters.
5. Symlinks `~/.tmux.conf` and `~/.wezterm.lua` to `extras/`, moving an existing file to `<file>.bak`.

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
  easy. `upstream` is kickstart; `origin` is this repo (public).
- Verify a change in a real Neovim before committing: `nvim --headless "+checkhealth" +qa` for
  errors; for an LSP or formatter, open a sample file headless and check
  `vim.lsp.get_clients({ bufnr = 0 })` attaches and a save formats it.
- To test from scratch without touching the real setup, point `XDG_CONFIG_HOME`, `XDG_DATA_HOME`,
  `XDG_STATE_HOME`, `XDG_CACHE_HOME` at a temporary folder with a **short path**: Mason fails with
  `ENAMETOOLONG` under long ones.
- After a plugin update (`:lua vim.pack.update()`), commit `nvim-pack-lock.json` with it.

## This repo is public

Anything committed is readable by anyone, including in history after it is deleted. Before every
commit and push, make sure the change has **no secrets** (tokens, API keys, passwords, private
keys), **no internal hostnames or IPs** (company domains, `.internal` / `.corp`, `10.x`,
`192.168.x`, `172.16-31.x`), and **no local or work-specific paths or names** (`/Users/<name>/`,
employer or client project names). Check the staged diff, not just the files you meant to change:

```sh
git diff --cached | grep '^+' | grep -niE \
  'ghp_|github_pat_|glpat-|sk-[A-Za-z0-9]{10}|AKIA[0-9A-Z]{12}|xox[abp]-|PRIVATE KEY|(api[_-]?key|token|secret|passw(or)?d)\s*[:=]|/Users/|\.internal|\.corp|\b10\.[0-9]+\.[0-9]+\.[0-9]+|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.'
```

No output means clean. If something is found, take it out before committing; if it was already
pushed, treat the secret as leaked: rotate it, then rewrite history.
Machine-specific values (API keys for an AI plugin, work proxies) go in an untracked file, e.g.
`lua/local.lua` listed in `.gitignore`, loaded with `pcall(require, 'local')`.
