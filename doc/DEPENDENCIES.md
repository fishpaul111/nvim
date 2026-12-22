# Neovim dependencies on Linux and WSL

On WSL, run the Linux commands inside your distro. Install the tools for the features you use, then
restart Neovim. Use `:messages` to review startup warnings.

## Base setup

- Base tools (Debian/Ubuntu):
  `sudo apt update && sudo apt install git curl ca-certificates tar gzip xz-utils unzip ripgrep xdg-utils`
- Wayland clipboard (Debian/Ubuntu): `sudo apt install wl-clipboard`
- X11 clipboard (Debian/Ubuntu): `sudo apt install xclip`

On other distros, use equivalent packages. `ripgrep` provides `rg`, and `xdg-utils` provides
`xdg-open`, which needs a browser/file handler in your session. Use `wl-clipboard` on Wayland
(including WSLg) or `xclip` on X11. On WSL without WSLg, with Windows interop enabled, download and
extract [Win32yank](https://github.com/equalsraf/win32yank/releases), then run
`install -Dm755 win32yank.exe "$HOME/.local/bin/win32yank.exe"` from the extracted directory. Check
clipboard detection with `:checkhealth vim.provider`.

## Neovim, fzf, and Node.js

Use your distro packages if they meet the version requirements: Neovim **0.12+**, fzf **0.36+**, and
a supported Node.js release with `npm` (for Mason's Pyright). Otherwise, use the relevant download
below. These upstream binaries target glibc Linux on x86-64 and ARM64; on other systems, use distro
packages or upstream builds.

Run this once in the shell where you'll paste the install commands. Keep the `PATH` export in your
shell startup file if needed for user-local tools.

```sh
mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
export PATH="$HOME/.local/bin:$PATH"
case "$(uname -m)" in
  x86_64) nvim_arch=x86_64; go_arch=amd64; upstream_arch=x64 ;;
  aarch64|arm64) nvim_arch=arm64; go_arch=arm64; upstream_arch=arm64 ;;
  *) unset nvim_arch go_arch upstream_arch; printf '%s\n' 'Use distro packages or upstream builds on this architecture.' ;;
esac
```

**Neovim:**

```sh
tmp=$(mktemp -d) &&
  curl -fsSL "https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-${nvim_arch:?}.tar.gz" -o "$tmp/nvim.tar.gz" &&
  tar -xzf "$tmp/nvim.tar.gz" -C "$HOME/.local/opt" &&
  ln -sfn "$HOME/.local/opt/nvim-linux-$nvim_arch/bin/nvim" "$HOME/.local/bin/nvim" && rm -r "$tmp"
```

**fzf:**

```sh
tmp=$(mktemp -d) &&
  curl -fsSL "https://github.com/junegunn/fzf/releases/download/v0.75.0/fzf-0.75.0-linux_${go_arch:?}.tar.gz" -o "$tmp/fzf.tar.gz" &&
  tar -xzf "$tmp/fzf.tar.gz" -C "$tmp" fzf &&
  install -m 755 "$tmp/fzf" "$HOME/.local/bin/fzf" && rm -r "$tmp"
```

**Node.js and npm:**

```sh
node_dist="node-v24.24.0-linux-${upstream_arch:?}"
node_url=https://nodejs.org/dist/v24.24.0
tmp=$(mktemp -d) &&
  curl -fsSL "$node_url/$node_dist.tar.xz" -o "$tmp/$node_dist.tar.xz" &&
  curl -fsSL "$node_url/SHASUMS256.txt" -o "$tmp/SHASUMS256.txt" &&
  (cd "$tmp" && awk -v file="$node_dist.tar.xz" '$2 == file' SHASUMS256.txt | sha256sum -c -) &&
  tar -xJf "$tmp/$node_dist.tar.xz" -C "$HOME/.local/opt" &&
  ln -sfn "$HOME/.local/opt/$node_dist/bin/node" "$HOME/.local/bin/node" &&
  ln -sfn "$HOME/.local/opt/$node_dist/bin/npm" "$HOME/.local/bin/npm" && rm -r "$tmp"
```

## Plugins and Mason tools

Open `nvim`: lazy.nvim installs the plugins using [lazy-lock.json](../../lazy-lock.json). Use
`:Lazy restore` to restore the locked versions. Mason installs `clangd`, `lua-language-server`,
`pyright`, `ruff`, and `stylua` and puts them on Neovim's `PATH`. No separate shell installs are
needed for editor use. Run `:MasonToolsInstall` to retry missing tools; check `:Mason` or
`:MasonLog` for results.

## Optional tmux workflow

Use tmux 3.2a or newer with `~/.config/tmux/tmux.conf`. If TPM isn't installed yet, run
`git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm`. Start tmux and press
`Ctrl+Space`, then `Shift+i`, to install the configured tmux plugins (vim-tmux-navigator and
tmux-resurrect). Neovim installs its side of [vim-tmux-navigator](../lua/plugins/tmux-navigator.lua)
through lazy.nvim. Reload an existing tmux server with `tmux source-file ~/.config/tmux/tmux.conf`.

- `Ctrl+h/j/k/l` moves between Neovim splits and tmux panes.
- In Normal mode, `Shift+h/l` switches buffers and `Shift+j/k` scrolls down/up half a page, exactly
  like `Ctrl+d/u`. The latter replaces the default `J` (join lines) and `K` (keyword help) actions.
- Tmux prefix key is current let to Ctrl+Space.
- Press the prefix key, then `|` for a left/right split, `-` for a top/bottom split, `e` to equalize
  neighboring panes, or `q` to close the active pane after confirmation. New panes start in the
  active pane's working directory.
- Press the prefix key, then `Shift+h/k` to swap the active pane backward in pane order, or
  `Shift+j/l` to swap it forward. Swaps wrap at the ends; focus follows the moved pane.
- Press the prefix key, then `Ctrl+s` to save a tmux layout or `Ctrl+r` to restore it.

## Tree-sitter

Tree-sitter works out of the box for C, Lua, and Markdown (including inline Markdown) with the
upstream Neovim build. [treesitter.lua](../plugins/treesitter.lua) enables highlighting and
indentation for configured filetypes when a parser is available; it does not install extra parsers.

For more parsers, install a C compiler: `sudo apt install build-essential` (Debian/Ubuntu), or use
your distro's equivalent. You also need the Tree-sitter CLI **0.26.1+**. Use your distro's
`tree-sitter-cli` package if it's new enough. Otherwise, build it with Cargo to avoid depending on
the release binary's glibc version. If you don't have a recent Rust toolchain, first run:

```sh
curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --no-modify-path
export PATH="$HOME/.cargo/bin:$PATH"
```

```sh
cargo install --locked --version 0.26.9 --root "$HOME/.local" tree-sitter-cli
```

For Python highlighting, run `:TSInstall python` in Neovim. For other languages, pass only the
parsers you use, for example:

```vim
:TSInstall bash cpp css go html java javascript json rust typescript tsx
```

Restart Neovim after the first parser install. Use `:checkhealth nvim-treesitter` for diagnostics
and `:TSUpdate` after updating the plugin.

For Python, Mason's Pyright handles type checking and completion, Ruff handles linting and
formatting, and Tree-sitter handles syntax highlighting. Use `Ctrl-X` then `Ctrl-O` in Insert mode
for completion, and `Space` then `m` to format.

## Formatting and whitespace

Install `uv` if needed: `curl -fsSL https://astral.sh/uv/install.sh | sh`.

| Feature                            | Install command (pick what you need)                                                                                                                               |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| C/C++ formatter                    | `sudo apt install clang-format` (Debian/Ubuntu)                                                                                                                    |
| C/C++ formatter pinned to 13 or 22 | Use your distro's versioned package if available, or install one version with `uv tool install 'clang-format==13.0.1'` or `uv tool install 'clang-format==22.1.0'` |
| Lua and Python formatters          | `:MasonInstall stylua ruff` in Neovim if Mason hasn't installed them yet                                                                                           |
| Shell formatter                    | Upstream shfmt **3.15.0** for Bash and Zsh; install using the commands below |
| Markdown formatter                 | `npm install -g --prefix "$HOME/.local" prettier` (requires Node.js and npm)                                                                                       |

Install upstream shfmt with Zsh support using the architecture setup above:

```sh
(
  set -e
  case "$go_arch" in
    amd64) sha=f2492d84c0608cccadabf7b1f94f0b669352f17c5d19ecac5f1418b6835f5e41 ;;
    arm64) sha=80d76b688845a088c186a33842ab92678de473535e8c4a52a8777d0c69bd435a ;;
  esac
  tmp=$(mktemp -d)
  trap 'rm -f "$tmp/shfmt"; rmdir "$tmp"' EXIT
  release="https://github.com/mvdan/sh/releases/download/v3.15.0"
  curl -fL "$release/shfmt_v3.15.0_linux_$go_arch" -o "$tmp/shfmt"
  printf '%s  %s\n' "$sha" "$tmp/shfmt" | sha256sum -c -
  sudo install -m 755 "$tmp/shfmt" /usr/local/bin/shfmt
)
hash -r
shfmt --version
```

- `<leader>` + `=` formats the buffer without saving. C/C++ tries `clang-format-22`, `clang-format`,
  then `clang-format-13`. Run `printf '13\n' > .nvim-clang-format` in a project root to pin version
  13 (or use `22`); `.clang-format` determines formatting style.
- Markdown uses Prettier with prose wrapping and a 100-column target; long links and code lines may
  exceed it.
- On save, `:StripTrailingWhitespace` uses `whitespace.nvim` to trim ordinary text. Use `<leader>` +
  `!` to save without trimming.
