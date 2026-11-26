{ config, pkgs, ... }:

let
  # Live symlinks into this repo, so edits (and lazy.nvim/doom writes) need no rebuild.
  repoConfig = name:
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nix-darwin/config/${name}";
in
{
  home.username = "stepbeek";
  home.homeDirectory = "/Users/stepbeek";

  # CLI tools migrated from `brew leaves`. Libraries that were only there as
  # build deps (qt, zlib, openssl@1.1, gobject-introspection, ...) are dropped;
  # use a per-project devShell when something needs them.
  home.packages = with pkgs; [
    # general CLI
    asciinema
    aspell
    fd
    findutils
    fzf
    gum
    btop
    htop
    httpie
    jq
    just
    lazygit
    neovim
    optipng
    tree-sitter
    typst
    vips
    wakeonlan
    watch
    watchexec
    watchman

    # vcs
    gh
    git-lfs
    jujutsu

    # networking
    mosh
    openconnect
    vegeta

    # containers (engine is services.colima below)
    docker-client
    docker-compose # also linked as a `docker compose` plugin
    docker-buildx
    docker-credential-helpers # osxkeychain, used by ~/.docker/config.json

    # cloud
    terraform

    # global defaults (previously via nvm/sdkman/pyenv or brew deps);
    # project-specific versions belong in a devShell + .envrc
    nodejs
    yarn
    python3
    jdk
    gradle
    ruby
    ripgrep
    ffmpeg
    nomad
    postgresql # psql
    cocoapods

    # languages & tooling
    babashka
    bbin
    clj-kondo
    clojure
    clojure-lsp
    go
    guile
    ktlint
    rustc
    cargo

    # mobile
    fastlane
    scrcpy

    # misc
    claude-agent-acp
    pgcli
  ];

  programs.git = {
    enable = true;
    ignores = [
      "**/.claude/settings.local.json"
      ".direnv/" # nix-direnv's cached dev shells
      ".DS_Store"
    ];
    settings = {
      user.name = "Stephen van Beek";
      user.email = "stephen.van.beek@hey.com";
      core.autocrlf = "input";
      pull.rebase = true;
      init.defaultBranch = "main";
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Stephen van Beek";
        email = "stephen.van.beek@hey.com";
      };

      ui = {
        editor = "nvim";
        default-command = "log"; # bare `jj` shows the log
        # Syntax-aware diffs; `jj diff --git` still gives a patch.
        diff-formatter = [ "${pkgs.difftastic}/bin/difft" "--color=always" "$left" "$right" ];
      };

      aliases = {
        # Pull the nearest bookmark(s) up to the last real change.
        tug = [ "bookmark" "advance" "--to" "@-" ];
        # All in-flight (mutable) work, plus @ and trunk for context.
        l = [ "log" "-r" "present(@) | present(trunk()) | mutable()" ];
        # Full history.
        la = [ "log" "-r" "all()" ];
      };
    };
  };

  programs.zsh = {
    enable = true;
    # Prezto's completion module runs compinit itself.
    enableCompletion = false;

    prezto = {
      enable = true;
      color = true;
      pmodules = [
        "environment"
        "terminal"
        "editor"
        "history"
        "directory"
        "spectrum"
        "utility"
        "completion"
        # no "prompt" module: starship draws the prompt
      ];
      editor.keymap = "emacs";
    };

    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';

    # Set PATH here rather than in profileExtra: prezto's zprofile runs after
    # profileExtra and prepends /opt/homebrew/bin and /usr/local/bin itself.
    initContent = ''
      path=(
        $HOME/.local/bin                       # claude, bbin
        $HOME/.config/emacs/bin                # doom
        /etc/profiles/per-user/$USER/bin       # Nix wins over Homebrew
        /run/current-system/sw/bin
        $path
        $HOME/go/bin
      )

      launchctl setenv PATH $PATH

      autoload -U +X bashcompinit && bashcompinit
      complete -o nospace -C terraform terraform

      # Dynamic jj completions (bookmarks, revisions, aliases).
      source <(COMPLETE=zsh jj)

      alias biff='clj -M:dev'

      export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.starship.enable = true;

  # Terminal multiplexer. Shell integration (auto-start in every zsh) stays
  # off; run `zellij` (or `zellij attach`) when you want a session. Config
  # lives in config/zellij (no `settings` here, so home-manager doesn't
  # generate a conflicting config.kdl).
  programs.zellij.enable = true;

  # Keys live in 1Password; its agent serves them (Touch ID per use).
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "~/.colima/ssh_config" ];
    settings."*".IdentityAgent =
      ''"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"'';
  };

  # Docker engine in a Lima VM, started at login. ~/.docker/config.json stays
  # unmanaged so `docker login` can keep writing registry auths to it.
  services.colima = {
    enable = true;
    profiles.default = {
      isActive = true; # make it the current docker context
      isService = true; # launchd agent, starts at login
      setDockerHost = true;
      settings = {
        cpu = 4;
        memory = 6; # GiB
        disk = 60; # GiB
        vmType = "vz";
        mountType = "virtiofs";
        rosetta = true; # fast amd64 images
      };
    };
  };

  home.file.".docker/cli-plugins/docker-compose".source =
    "${pkgs.docker-compose}/libexec/docker/cli-plugins/docker-compose";
  home.file.".docker/cli-plugins/docker-buildx".source =
    "${pkgs.docker-buildx}/libexec/docker/cli-plugins/docker-buildx";

  programs.neovide = {
    enable = true;
    # Detach from the terminal so the shell prompt comes back after `neovide`.
    settings.fork = true;
  };

  xdg.configFile."nvim".source = repoConfig "nvim";
  xdg.configFile."doom".source = repoConfig "doom";
  xdg.configFile."zellij".source = repoConfig "zellij";

  # Only the global instructions file; the rest of ~/.claude is Claude Code's state.
  home.file.".claude/CLAUDE.md".source = repoConfig "claude/CLAUDE.md";

  programs.home-manager.enable = true;

  # Used for backwards compatibility; read the changelog before changing.
  home.stateVersion = "26.05";
}
