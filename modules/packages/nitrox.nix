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

    makeWrapper "${dotnet-runtime_9}/bin/dotnet" "$out/bin/nitrox" \
      --add-flags "$out/lib/nitrox/Nitrox.Launcher.dll" \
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
