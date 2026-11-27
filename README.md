# Dotfiles

Active configuration captured from my Apple Silicon Mac and Workhorse on 2026-10-31.
The Windows setup is under Windows (Legion). The Git template keeps identity
and signing-key fields blank, as in the original repository.

## Files

| Repository path | Location on this Mac |
| --- | --- |
| `.bash_profile`, `.bashrc`, `.profile` | Same names under `$HOME` |
| `.zprofile`, `.zshenv`, `.zshrc` | Same names under `$HOME` |
| `shell/` | `~/.config/shell/` |
| `.tmux.conf` | `~/.tmux.conf` |
| `nvim/` | `~/.config/nvim/` |
| `ghostty/config` | `~/Library/Application Support/com.mitchellh.ghostty/config` |
| `terminal-style/Reference.terminal` | `~/.config/terminal-style/Reference.terminal` |
| `.gitconfig` | Git settings template; fill in identity before using |

Shell history, logs, caches, generated completions, installed plugins, runtimes,
credentials, and private keys are intentionally excluded. Neovim's installed
plugins are represented by `nvim/lazy-lock.json`.

## Dependencies

This snapshot uses Neovim 0.11.6, tmux next-3.6, Ghostty 1.3.1, and the
ComicShanns Nerd Font. The captured nvim-lspconfig requires Neovim 0.11.3+;
the configuration uses `vim.lsp.config`.
The shell configuration uses Apple Silicon Homebrew paths under `/opt/homebrew`.

The Mac Neovim config loads my [nb](https://github.com/aryanrsuri/nb) plugin
when its checkout is present at `~/programming/nb`. To enable notebook
navigation, clone it there and build its CLI into the directory already on the
shell's `PATH`:

```sh
mkdir -p "$HOME/programming"
git clone https://github.com/aryanrsuri/nb.git "$HOME/programming/nb"
mkdir -p "$HOME/programming/nb/bin"
cd "$HOME/programming/nb"
go build -o bin/nb .
```

Use the Go version required by nb's `go.mod`. The nb checkout at capture time
was `9183854754fac4f60e923f671a31802292889064`.
Neovim bootstraps lazy.nvim on first launch; use `:Lazy restore` to restore the
locked plugin revisions. Mason configures clangd, pyright, gopls, and
rust-analyzer. Install `ruff` separately for Python formatting and `ripgrep`
for Telescope live grep.

`.zshenv` sources `~/.cargo/env` unconditionally, so install Rust with rustup
before using it. Optional integrations load nvm and Bun when present. Bash Git
completion currently loads from `~/.oh-my-zsh/plugins/gitfast/git-completion.bash`
when that existing checkout is available; the shell does not load the Oh My Zsh
theme framework. Deno's generated completion is not versioned; recreate it if
using Deno:

```sh
mkdir -p "$HOME/.zsh/completions"
deno completions zsh > "$HOME/.zsh/completions/_deno.zsh"
```

The PATH also includes optional OrbStack and Coursier locations. Personal
shortcuts reference `~/programming/MASTER.txt` and `~/Documents/Sync`; those
documents are not included.

## Restore

Complete the dependencies above first. These commands replace configuration
files; back up any existing setup before running them. From this repository:

```sh
mkdir -p "$HOME/.config/shell" "$HOME/.config/nvim/colors" \
  "$HOME/.config/terminal-style" \
  "$HOME/Library/Application Support/com.mitchellh.ghostty"
cp .bash_profile .bashrc .profile .zprofile .zshenv .zshrc .tmux.conf "$HOME/"
cp shell/env.sh shell/interactive.sh "$HOME/.config/shell/"
cp nvim/init.lua nvim/lazy-lock.json "$HOME/.config/nvim/"
cp nvim/colors/reference.lua "$HOME/.config/nvim/colors/"
cp ghostty/config "$HOME/Library/Application Support/com.mitchellh.ghostty/config"
cp -R terminal-style/dark terminal-style/light "$HOME/.config/terminal-style/"
cp terminal-style/Reference.terminal "$HOME/.config/terminal-style/"
```

For Terminal.app, open `terminal-style/Reference.terminal` to import the matching
profile. Ghostty uses its config directly. Reload Ghostty's configuration and
start a new shell after restoring.

Set `user.name`, `user.email`, and `user.signingkey` in a personal copy of
`.gitconfig` before installing it; commit and tag signing are enabled.

## Behavior

Both Bash and Zsh use the shared one-line prompt, vi editing, aliases, and
history settings. The `workhorse` alias connects over SSH and attaches to the remote tmux
session `working`. To open a local shell:

```sh
TERM_STYLE_NO_TMUX=1 zsh
```

tmux uses Ctrl-Space as its prefix; prefix + `r` reloads `.tmux.conf`.
Neovim uses Space as its leader: `ff` finds files, `fg` searches text, and `e`
toggles Neo-tree. The reference colorscheme shares its ANSI palette with
Ghostty and the Terminal profile.

## Mac and Workhorse additions (2026-10-31)

`workhorse/` mirrors selected paths under `/home/aryan`: shell startup files,
shared shell configuration, tmux, Neovim and its live theme refresh scripts,
terminal palettes, btop, Jujutsu, Helix, Fish, lazygit, Go environment and
`.local/bin/term-theme`. Restore these on Workhorse, not on the Mac.
Its Git configuration is an identity-free template, like the root template.

Additional Mac mappings:

| Repository path | Destination |
| --- | --- |
| `.aerospace.toml` | `~/.aerospace.toml` |
| `config/` | Corresponding paths in `~/.config/` |
| `ssh/config` | `~/.ssh/config` |
| `bin/term-theme` | `~/.local/bin/term-theme` |
| `launchagents/` | `~/Library/LaunchAgents/` |
| `terminal-style/dark`, `terminal-style/light` | `~/.config/terminal-style/` |
| Both `terminal-style/*.terminal` profiles | Import into Terminal.app |

Copy both palette directories before starting tmux. Initialize the local theme
with `~/.local/bin/term-theme`; initialize Workhorse with
`~/.local/bin/term-theme dark` (or `light`). The `current` symlink is runtime state.
Copy the entire Neovim config tree on each respective machine.

### Ghostty transparency (2026-11-08)

The Mac's `ghostty/config` owns opacity (`0.80`), blur (`30`), and
`background-opacity-cells = true`. The light/dark Ghostty palettes define colors
only. Install the main config at
`~/Library/Application Support/com.mitchellh.ghostty/config`; Ghostty renders SSH
tabs locally, so these settings belong on the Mac.

Workhorse's `workhorse/.config/terminal-style/{dark,light}/theme.tmux` files use
`bg=default` for both `window-style` and `window-active-style`, inheriting the
terminal background. Copy them to the corresponding paths under `/home/aryan`
and apply the selected theme to an existing tmux server with:

```sh
tmux source-file ~/.config/terminal-style/current/theme.tmux
```

Reload Ghostty with Command-Shift-comma after installing its config. If opacity
does not update, restart Ghostty after saving any active local work.

The Mac LaunchAgent runs `macnotify --retry 5,15 term-theme --sync`, which follows
macOS appearance and sends the selected theme over SSH to Workhorse. It uses
absolute `/Users/aryansuri` paths. Install `macnotify` separately from
https://github.com/aryanrsuri/macnotify (captured revision
`cc2ec2541f1fb9e039ecb88e88892c379ef7fc83`). Its binary is not a dotfile.
The Workhorse SSH name depends on local/Tailscale name resolution; the SSH
configuration also includes the locally generated OrbStack configuration.
`vpnstatus` requires Tailscale, curl and jq; interactive shells invoke fastfetch.

This is a selected configuration snapshot, not a complete home-directory backup.
Credentials, SSH keys, known_hosts, agent auth/session data, system VPN state,
logs, caches, installed binaries and old backup copies are excluded.

## Windows (Legion)

Use native PowerShell 7 and WezTerm. The Reference palettes follow the Windows
app appearance and share the colors used by Ghostty. The `workhorse` PowerShell
command and the WezTerm launch menu connect to tmux session `working`.

Install with [Scoop](https://scoop.sh/). Git can come from Scoop or an existing
Git for Windows installation. Install Tailscale with WinGet for its Windows service.

```powershell
scoop install git
scoop bucket add extras
scoop bucket add nerd-fonts
scoop install pwsh gh wezterm neovim ripgrep fd helix
scoop install nerd-fonts/ComicShannsMono-NF
winget install --exact --id Tailscale.Tailscale
```

From this repository in PowerShell 7, back up any existing destination files,
then copy the Windows configs.

```powershell
New-Item -ItemType Directory -Force (Split-Path $PROFILE), "$HOME/.ssh", "$env:APPDATA/helix" | Out-Null
Copy-Item windows/Microsoft.PowerShell_profile.ps1 $PROFILE
Copy-Item windows/ssh.config "$HOME/.ssh/config"
Copy-Item wezterm/wezterm.lua "$HOME/.wezterm.lua"
Copy-Item config/helix/config.toml "$env:APPDATA/helix/config.toml"
Copy-Item -Recurse nvim (Join-Path $env:LOCALAPPDATA 'nvim')
git config --global --add include.path ((Resolve-Path windows/gitconfig).Path.Replace('\', '/'))
git config --global user.name '<your name>'
git config --global user.email '<your email>'
```

Run `nvim` to bootstrap its plugins. Use `:Lazy restore` for the locked versions.
Windows installs language servers on demand through `:Mason`. The Git include
uses unsigned commits until a local signing key is configured.

Sign in to Tailscale and make sure MagicDNS resolves `workhorse`. Use
`ssh workhorse` for a plain SSH shell, or `workhorse` to attach to tmux. If
Workhorse requires an OpenSSH key, create a device-specific key and authorize
its public half on Workhorse. The SSH config expects the private key at
`~/.ssh/id_ed25519_workhorse`. Account credentials and keys stay local.

Use Tailscale's exit-node menu to select a Mullvad server if the tailnet has
the Mullvad add-on. Workhorse is reachable over the tailnet with or without
an exit node.

### Tiling window manager

Install GlazeWM with `scoop install extras/glazewm`. Copy both files from
`windows/glazewm/` into `$HOME/.glzr/glazewm/`, then launch GlazeWM from Start.
Enable **Run on system startup** from its tray menu if you want it at sign-in.

The Windows config uses the same 32 workspace shortcuts and service-mode keys as
`.aerospace.toml`. `Alt+Tab` switches to the recent workspace. The first five
numbered workspaces prefer the left monitor and the next five prefer the second
monitor when it is connected.

`Alt+,` toggles a maximized tile. `Alt+-` and `Alt+=` resize by 50 pixels on each
available axis. The service-mode direction keys use GlazeWM's directional move
into neighboring splits.
