{
  config,
  pkgs,
  lib,
  username,
  ...
}:

{
  imports = [
    ./common.nix
  ];

  custom.secrets.enable = true;
  custom.gpg.enable = lib.mkDefault true;

  programs.ssh.settings."*" = {
    IgnoreUnknown = "UseKeychain";
    UseKeychain = true;
    IdentityAgent = "~/.ssh/agent.sock";
  };

  # The launchd ssh-agent's socket path changes every login, so expose it at a fixed path
  # that IdentityAgent above can name, and load Keychain-stored passphrases into the agent.
  launchd.agents.ssh-agent-link = {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          sock="''${SSH_AUTH_SOCK:-$(/bin/launchctl getenv SSH_AUTH_SOCK)}"
          if [ -z "$sock" ]; then echo "ssh-agent-link: no SSH_AUTH_SOCK" >&2; exit 1; fi
          /bin/ln -sfn "$sock" "${config.home.homeDirectory}/.ssh/agent.sock"
          SSH_AUTH_SOCK="$sock" /usr/bin/ssh-add --apple-load-keychain -q
        ''
      ];
      RunAtLoad = true;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/ssh-agent-link.log";
    };
  };


  programs.ghostty.package = null; # installed via brew

  home.username = username;
  home.homeDirectory = "/Users/${username}";
}
