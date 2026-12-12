{ ... }:
{
  flake.wrappers.steam =
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.modules.default ];

      package = pkgs.steam.override {
        # Fonts for the Steam UI
        extraPkgs =
          p: with p; [
            noto-fonts
            noto-fonts-cjk-sans
            noto-fonts-color-emoji
          ];
      };

      binName = "steam";
      exePath = "bin/steam";
    };
}
