{ pkgs, inputs, lib, ... }:
{
  programs.zen-browser.enable = true;

  home.packages = with pkgs; [
    pear-desktop
    inputs.helium.packages.${system}.default
    telegram-desktop
    mangohud
    libresprite
    pied
    tdf
    nautilus
    t3code
    nitrox
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/xhtml+xml" = "zen-beta.desktop";
      "text/html" = "zen-beta.desktop";
      "text/xml" = "zen-beta.desktop";
      "x-scheme-handler/ftp" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
    };
  };

  home.sessionVariables = {
    BROWSER = "zen-beta";
  };

  # Nitrox hands the game its own directory via `--nitrox /home/pasha/.local/share/nitrox`
  # and refuses to load if that path doesn't exist. The game runs under Proton, where
  # Wine resolves a leading `/` against the *current* drive, and Steam maps its library
  # to drive S: (pfx/dosdevices/s: -> $HOME/.local/share/Steam). So in-game the path
  # becomes S:\home\pasha\.local\share\nitrox = $HOME/.local/share/Steam/home/... which
  # doesn't exist, and the mod silently bails with "launcher path was not provided".
  # Bridging the drive root to /home makes any host path under /home resolvable.
  home.activation.nitroxProtonLauncherPath = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    steamRoot="$HOME/.local/share/Steam"
    if [ -d "$steamRoot" ] && [ ! -e "$steamRoot/home" ] && [ ! -L "$steamRoot/home" ]; then
      run ln -sfn /home "$steamRoot/home"
    fi
  '';
}
