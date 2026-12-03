{ inputs, pkgs, lib, vars, ... }:
let
  wraps = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
  inherit (wraps) niri kitty neovim git firefox spotify discord;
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

  environment.systemPackages = [ kitty neovim git firefox spotify discord ];

  system.stateVersion = "26.05"; # DO NOT TOUCH IT AFTER THE FIRST INSTALLATION
}
