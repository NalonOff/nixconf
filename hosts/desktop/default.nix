{
  inputs,
  pkgs,
  lib,
  vars,
  ...
}:
let
  wraps = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
  inherit (wraps)
    niri
    kitty
    neovim
    git
    firefox
    spotify
    discord
    steam
    ;
in
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./impermanence.nix
  ];

  users.mutableUsers = false;
  users.users.${vars.username}.hashedPasswordFile = "/persist/secrets/${vars.username}.hash";

  programs.niri = {
    enable = true;
    package = niri;
  };

  services.gnome.gcr-ssh-agent.enable = false;

  # No greeter: hyprlock locks the session at startup
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = lib.getExe' niri "niri-session";
      user = vars.username;
    };
  };

  security.pam.services.hyprlock = { };

  # What programs.steam would enable, needed by the FHS env and the games
  hardware.graphics.enable32Bit = true;
  hardware.steam-hardware.enable = true;
  services.pipewire.alsa.support32Bit = true;

  environment.systemPackages = [
    kitty
    neovim
    git
    firefox
    spotify
    discord
    steam
  ];

  system.stateVersion = "26.11"; # DO NOT TOUCH IT AFTER THE FIRST INSTALLATION
}
