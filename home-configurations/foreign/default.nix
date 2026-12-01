{ config, pkgs, lib, flakes, ... }: {
  home.stateVersion = "24.11";

  imports = [
    ./trampolines.nix
  ];

  # Nix configuration
  nix = {
    # NOTE that this is not used to update Nix, it is used to validate the config and only that.
    package = pkgs.nixVersions.latest;

    extraOptions = ''
      experimental-features = nix-command flakes

      keep-outputs = true
      keep-derivations = true
    '';

    # Always uses system's flakes instead of downloading or updating.
    registry = {
      nixpkgs.flake = flakes.nixpkgs;
    };

    # More caches
    settings.extra-substituters = [ "https://nix-community.cachix.org/" ];
    settings.extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # Keep "home-manager" installed and updated
  programs.home-manager.enable = true;

  # Locale stuff
  # I've tried to set everything as I wanted using `home.language`, but locale/mosh/man only seem to accept LANG & LC_ALL.
  home.sessionVariables.LANG = "en_GB.UTF-8";
  home.sessionVariables.LC_ALL = "en_IE.UTF-8";

  # For the Amp GUI to find amp-cli
  home.file.amp-bin = {
    target = ".amp/bin/amp";
    source =
      lib.getExe (pkgs.callPackage ../../packages/scripts {
        scriptName = "direnv-amp";
        sourceName = "direnv-exec";
        substitutions = {
          "\${HARDCODED_EXECUTABLE:-}" = "${pkgs.amp-cli}/bin/amp";
          "#extra-env" = "export BASH_ENV=\"$HOME/.amp/direnv-load.sh\"";
          "either_exec " = "source ";
        };
      });
  };

  home.file.amp-direnv = {
    target = ".amp/direnv-load.sh";
    source = pkgs.writeShellScript "direnv-load.sh" ''
      unset BASH_ENV
      if [ -z "''${__AMP_DIRENV_LOADING:-}" ] && command -v direnv >/dev/null 2>&1; then
        export __AMP_DIRENV_LOADING=1
        eval "''$(DIRENV_LOG_FORMAT= direnv export bash 2>/dev/null)"
        unset __AMP_DIRENV_LOADING
      fi
    '';
  };

  # Unecessary
  programs.command-not-found.enable = false;

  # More packages
  home.packages = with pkgs; [
    amp-cli
    aria2
    borg-sans-mono
    claude-monitor
    dbeaver-bin
    gh
    gnupg
    heroku
    htop
    iproute2mac
    mosh
    paseo
    postman
    procps
    ripgrep
    tmux
    # used within launchd agents
    aerospace
    monitorcontrol
    stats
  ];

  # Borg Sans is good!
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ "Borg Sans Mono" ];
  };

  # Aerospace agent
  launchd.agents.aerospace = {
    enable = true;
    config = {
      Label = "io.github.nikitabobko.aerospace";
      ProcessType = "Background";
      ProgramArguments = [ "/Users/pedrohlc/Applications/Home Manager Apps/AeroSpace.app/Contents/MacOS/AeroSpace" ];
      RunAtLoad = true;
      KeepAlive = true;
      Nice = -10;
    };
  };

  # AutoRaise agent
  launchd.agents.stats = {
    enable = true;
    config = {
      Label = "com.mac-stats";
      ProcessType = "Background";
      ProgramArguments = [ "/Users/pedrohlc/Applications/Home Manager Apps/Stats.app/Contents/MacOS/Stats" ];
      RunAtLoad = true;
      KeepAlive = true;
      Nice = 15;
    };
  };

  # AutoRaise agent
  launchd.agents.monitorcontrol = {
    enable = true;
    config = {
      Label = "app.monitorcontrol";
      ProcessType = "Background";
      ProgramArguments = [ "/Users/pedrohlc/Applications/Home Manager Apps/MonitorControl.app/Contents/MacOS/MonitorControl" ];
      RunAtLoad = true;
      KeepAlive = true;
      Nice = 10;
    };
  };

  # Paseo daemon, inside Timeline Core's dev shell
  launchd.agents.paseo = {
    enable = true;
    config = {
      Label = "sh.paseo.daemon";
      ProcessType = "Interactive";
      WorkingDirectory = "/Users/pedrohlc/Projects/co.timeline/core";
      ProgramArguments = [
        (lib.getExe (pkgs.callPackage ../../packages/scripts {
          scriptName = "direnv-paseo";
          sourceName = "direnv-exec";
          substitutions = {
            "\${HARDCODED_EXECUTABLE:-}" = "${pkgs.paseo}/bin/paseo";
          };
        }))
        "daemon"
        "run"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 30;
      StandardOutPath = "/Users/pedrohlc/.paseo/launchd.log";
      StandardErrorPath = "/Users/pedrohlc/.paseo/launchd.log";
    };
  };

  # This is for reusing the versioned flakes inputs for CLI commands.
  # HomeManager does not provide `nixpkgs.flake.setNixPath`
  nix.nixPath = lib.mkDefault [ "nixpkgs=flake:nixpkgs" ];
}
