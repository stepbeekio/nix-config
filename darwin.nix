{ pkgs, ... }:

{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # The Determinate installer manages the Nix daemon and nix.conf itself.
  nix.enable = false;

  # nix.gc needs nix.enable, so schedule garbage collection ourselves. Runs as
  # root so old system generations get cleaned too.
  launchd.daemons.nix-gc.serviceConfig = {
    ProgramArguments = [
      "/nix/var/nix/profiles/default/bin/nix-collect-garbage"
      "--delete-older-than"
      "30d"
    ];
    StartCalendarInterval = [{ Weekday = 0; Hour = 3; Minute = 0; }]; # Sundays 03:00
    StandardOutPath = "/var/log/nix-gc.log";
    StandardErrorPath = "/var/log/nix-gc.log";
  };

  system.primaryUser = "stepbeek";
  users.users.stepbeek.home = "/Users/stepbeek";

  # Keep /etc/zshenv wired up so Nix paths land on PATH; the user's zsh/prezto
  # setup lives in home.nix, and prezto runs compinit itself.
  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true; # Touch ID inside tmux/zellij
  };

  # Mirrors the current settings, so switching changes nothing; edit to taste.
  system.defaults = {
    dock = {
      autohide = false;
      tilesize = 72;
    };
    finder.FXPreferredViewStyle = "glyv"; # gallery view
    trackpad = {
      Clicking = false; # tap to click
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = false;
    };
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      ApplePressAndHoldEnabled = false; # key repeat instead of accent picker
      "com.apple.swipescrolldirection" = false; # natural scrolling off
    };
    screencapture.location = "~/Documents/";
  };

  # Homebrew stays for GUI apps and the few things nixpkgs doesn't cover well.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # Anything not declared below gets uninstalled on switch.
      cleanup = "uninstall";
    };

    taps = [
      "jimeh/emacs-builds"
    ];

    brews = [
      "carthage" # not in nixpkgs
    ];

    casks = [
      "jimeh/emacs-builds/emacs-app" # what's installed; homebrew/cask's emacs-app is a different build
      "1password"
      "beekeeper-studio"
      "claude"
      "firefox"
      "font-jetbrains-mono-nerd-font"
      "ghostty"
      "gimp"
      "moonlight"
      "ngrok"
      "react-native-debugger"
      "rectangle"
      "signal"
      "slack"
      "thunderbird"
      "vlc"
      "whatsapp"
    ];
  };

  # Used for backwards compatibility; read the changelog before changing.
  system.stateVersion = 6;
}
