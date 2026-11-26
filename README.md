# nix-darwin

Declarative setup for my Mac (`Stephens-MacBook-Air`), using
[nix-darwin](https://github.com/nix-darwin/nix-darwin) and
[home-manager](https://github.com/nix-community/home-manager).

## Layout

| Path          | What it covers                                                        |
| ------------- | --------------------------------------------------------------------- |
| `flake.nix`   | Inputs (nixpkgs unstable, nix-darwin, home-manager) and the host.     |
| `darwin.nix`  | System level: macOS defaults, Touch ID sudo, Homebrew casks.          |
| `home.nix`    | User level: CLI packages, git/jj, zsh + prezto, zellij, ssh, direnv, colima. |
| `config/nvim` | LazyVim config, symlinked to `~/.config/nvim`.                        |
| `config/doom` | Doom Emacs config, symlinked to `~/.config/doom`.                     |
| `config/zellij` | Zellij config, symlinked to `~/.config/zellij`.                     |

The `config/` directories are live symlinks into this repo, so edits take
effect immediately without a rebuild.

## Usage

Apply changes:

```sh
sudo darwin-rebuild switch --flake ~/.config/nix-darwin
```

Update inputs, then apply:

```sh
nix flake update --flake ~/.config/nix-darwin
sudo darwin-rebuild switch --flake ~/.config/nix-darwin
```

## Things to know

- Nix itself is installed and managed by the Determinate installer
  (`nix.enable = false`).
- Homebrew is used only for GUI apps and the odd missing package. Anything
  not declared in `darwin.nix` is **uninstalled** on switch.
- Dotfiles that home-manager takes over are kept with a `.before-nix` suffix.
- Project-specific toolchains belong in a per-project devShell + `.envrc`,
  not in `home.nix`.
- SSH keys live in 1Password; its agent serves them.
- Docker runs via colima, started at login.
