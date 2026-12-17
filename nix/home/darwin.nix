# User config shared by every Mac.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
{
  home.packages = with pkgs; [
    # Containers and Kubernetes. Colima is the only Docker runtime.
    colima
    docker-client
    k9s
    kubectl
    kubernetes-helm
    qemu # colima VMs use vmType qemu

    pinentry_mac # gpg passphrase prompts

    # Media tools, kept off the Pi's SD card (yt-dlp alone is 650 MB).
    exiftool
    imagemagick
    yt-dlp
  ];

  # Per-project runtime versions from mise.toml, .tool-versions and .nvmrc.
  # Mac-only: its closure is 520 MB and the Pi has no mise projects.
  programs.mise.enable = true;

  home.sessionPath = [ "$HOME/.local/scripts" ];

  # Home server endpoints: Caddy's internal CA and the SearXNG JSON API.
  home.sessionVariables = {
    NODE_EXTRA_CA_CERTS = "${config.home.homeDirectory}/.certs/home-ca.pem";
    SEARXNG_URL = "https://search.home.arpa";
  };

  programs.zsh = {
    shellAliases = {
      k = "kubectl";
      work = "cd $HOME/Work";
    };
    initContent = ''
      source <(kubectl completion zsh)
    '';
  };

  home.file.".local/scripts".source = link ".local/scripts";

  xdg.configFile = {
    "aerospace".source = link ".config/aerospace";
    "ghostty".source = link ".config/ghostty";
    "neovide".source = link ".config/neovide";
    # Files, not the folder: Zed writes conversations/ and prompts/ next to them.
    "zed/settings.json".source = link ".config/zed/settings.json";
    "zed/keymap.json".source = link ".config/zed/keymap.json";
    "zed/tasks.json".source = link ".config/zed/tasks.json";
  };

  # The shared hosts are in common.nix. The Macs add Colima's generated hosts
  # and keep key passphrases in the Keychain.
  programs.ssh = {
    includes = [
      "~/.colima/ssh_config"
      "~/.config/colima/ssh_config"
    ];
    settings."*" = {
      AddKeysToAgent = "yes";
      UseKeychain = "yes";
    };
  };

  # Each Mac has one SSH key at the default path, registered on GitHub as a
  # signing key, so commits show as Verified.
  programs.git.signing = {
    format = "ssh";
    key = "~/.ssh/id_ed25519.pub";
    signByDefault = true;
  };
}
