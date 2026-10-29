{ pkgs, ... }:

{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # The Determinate installer manages the Nix daemon and nix.conf itself.
  nix.enable = false;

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
      "font-jetbrains-mono-nerd-font"
      "ghostty"
      "gimp"
      "moonlight"
      "ngrok"
      "react-native-debugger"
    ];
  };

  # Used for backwards compatibility; read the changelog before changing.
  system.stateVersion = 6;
}
