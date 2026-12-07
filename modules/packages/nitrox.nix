{
  lib,
  stdenv,
  fetchurl,
  unzip,
  makeWrapper,
  autoPatchelfHook,
  dotnet-runtime_9,
  libGL,
  libxkbcommon,
  fontconfig,
  freetype,
  libx11,
  libxrandr,
  libxi,
  libxcursor,
  libxext,
  libice,
  libsm,
  writeShellScript,
}:

let
  runtimeLibs = [
    libGL
    libxkbcommon
    fontconfig
    freetype
    libx11
    libxrandr
    libxi
    libxcursor
    libxext
    libice
    libsm
  ];

  # The launcher copies its bundled net472 assemblies (NitroxPatcher.dll) into
  # Subnautica_Data/Managed with File.Copy, which preserves the source file
  # mode and mtime. Files shipped from the Nix store are read-only (0444), so
  # that first copy lands in the game directory as 0444 too and the *next*
  # launch dies with System.UnauthorizedAccessException when it tries to
  # overwrite it. Run the launcher from a writable copy instead.
  launcher = writeShellScript "nitrox-launcher" ''
    set -eu

    payload="$NITROX_PAYLOAD"
    data="''${NITROX_DATA_DIR:-''${XDG_DATA_HOME:-''${HOME}/.local/share}/nitrox}"

    if [ ! -f "$data/.payload" ] || [ "$(cat "$data/.payload")" != "$payload" ]; then
      mkdir -p "$data"
      cp -rf "$payload"/. "$data"/
      chmod -R u+w "$data"
      printf '%s' "$payload" > "$data/.payload"
    fi

    exec "$NITROX_DOTNET" "$data/Nitrox.Launcher.dll" "$@"
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nitrox";
  version = "1.8.1.0";

  src = fetchurl {
    url = "https://github.com/SubnauticaNitrox/Nitrox/releases/download/${finalAttrs.version}/Nitrox_${finalAttrs.version}_linux_x64.zip";
    hash = "sha256-EkEeJ3VIMVZM0fwBztgwtKFbzhocOWP/7jkQUK9iETw=";
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
    autoPatchelfHook
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ]
  ++ runtimeLibs;

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    mkdir source
    unzip -q "$src" -d source
    cd source
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/nitrox" "$out/bin"
    cp -r ./. "$out/lib/nitrox/"
    chmod +x "$out/lib/nitrox/Nitrox.Launcher" \
      "$out/lib/nitrox/Nitrox.Server.Subnautica"

    makeWrapper "${launcher}" "$out/bin/nitrox" \
      --set NITROX_PAYLOAD "$out/lib/nitrox" \
      --set NITROX_DOTNET "${dotnet-runtime_9}/bin/dotnet" \
      --set DOTNET_ROOT "${dotnet-runtime_9}/share/dotnet" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

    makeWrapper "${dotnet-runtime_9}/bin/dotnet" "$out/bin/nitrox-server" \
      --add-flags "$out/lib/nitrox/Nitrox.Server.Subnautica.dll" \
      --set DOTNET_ROOT "${dotnet-runtime_9}/share/dotnet" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

    runHook postInstall
  '';

  meta = {
    description = "Multiplayer mod and launcher for Subnautica";
    homepage = "https://nitrox.rux.gg";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "nitrox";
  };
})
