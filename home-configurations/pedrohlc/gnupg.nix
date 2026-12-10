utils: with utils;

{
  programs.git.signing.signer = mkIf hasGitKey (getExe (pkgs.callPackage ../../packages/scripts {
    scriptName = "git-gpg";
    substitutions = {
      "@GPG@" = getExe config.programs.gpg.package;
      "@PS@" = if isMacOS then "/bin/ps" else "${pkgs.procps}/bin/ps";
    };
  }));

  programs.fish.interactiveShellInit = mkIf (isNixOS || isMacOS) ''
    if set -l terminal (${bin.tty})
      set -gx GPG_TTY "$terminal"
      if set -q SSH_CONNECTION
        set -gx PINENTRY_USER_DATA tui
      end
    end
  '';

  services.gpg-agent = mkIf isMacOS {
    enable = true;
    pinentry.package = pkgs.callPackage ../../packages/scripts {
      scriptName = "pinentry";
      substitutions = {
        "@PINENTRY_TUI@" = "${pkgs.pinentry-curses}/bin/pinentry-curses";
        "@PINENTRY_GUI@" = getExe pkgs.pinentry_mac;
      };
    };
  };
}
