{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeDesktopItem,
  copyDesktopItems,
  alsa-lib,
  fontconfig,
  freetype,
  glib,
  gtk3,
  libglvnd,
  libpulseaudio,
  libx11,
  libxcb,
  libxkbcommon,
  libxshmfence,
  pam,
  pipewire,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
  manifest,
  icon,
}:
let
  manifestLines = lib.splitString "\n" (builtins.readFile "${manifest}");

  findManifestLine =
    predicate: description:
    let
      found = lib.findFirst predicate null manifestLines;
    in
    if found == null then throw "tern manifest: missing ${description}" else found;

  versionLine = findManifestLine (line: lib.hasPrefix "version " line) "version";
  version = builtins.elemAt (lib.splitString " " versionLine) 1;

  assetTarget =
    {
      x86_64-linux = "linux-x86_64";
      aarch64-linux = "linux-arm64";
    }
    .${
      stdenv.hostPlatform.system
    } or (throw "tern: unsupported system ${stdenv.hostPlatform.system}");

  assetName = "Tern-${version}-${assetTarget}.tar.gz";

  assetLine = findManifestLine (
    line:
    let
      parts = lib.splitString " " line;
    in
    builtins.length parts == 5
    && builtins.elemAt parts 0 == "file"
    && builtins.elemAt parts 3 == assetTarget
    && builtins.elemAt parts 4 == assetName
  ) "asset ${assetName} for ${assetTarget}";

  assetParts = lib.splitString " " assetLine;
  assetHash = builtins.convertHash {
    hash = builtins.elemAt assetParts 1;
    hashAlgo = "sha256";
    toHashFormat = "sri";
  };

  runtimeLibs = [
    stdenv.cc.cc.lib
    alsa-lib
    fontconfig
    freetype
    glib
    gtk3
    libglvnd
    libpulseaudio
    libx11
    libxcb
    libxkbcommon
    libxshmfence
    pam
    pipewire
    vulkan-loader
    wayland
    webkitgtk_4_1
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "tern";
  inherit version;

  src = fetchurl {
    inherit (finalAttrs) version;
    name = assetName;
    url = "https://github.com/stencil-hq/tern/releases/download/v${version}/${assetName}";
    hash = assetHash;
  };

  sourceRoot = "tern";

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = runtimeLibs;

  # The binary dlopens its graphics, audio, and webview libraries at runtime.
  appendRunpaths = [ (lib.makeLibraryPath runtimeLibs) ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 tern "$out/bin/tern"
    install -Dm644 LICENSE "$out/share/doc/tern/LICENSE"
    install -Dm644 THIRD-PARTY-NOTICES.txt "$out/share/doc/tern/THIRD-PARTY-NOTICES.txt"
    install -Dm644 "${icon}" "$out/share/icons/hicolor/512x512/apps/so.stencil.tern.png"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "so.stencil.tern";
      desktopName = "Tern";
      exec = "tern %U";
      icon = "so.stencil.tern";
      startupWMClass = "so.stencil.tern";
      categories = [
        "System"
        "TerminalEmulator"
      ];
      terminal = false;
    })
  ];

  meta = {
    description = "Terminal with the workspace wired in";
    homepage = "https://github.com/stencil-hq/tern";
    changelog = "https://github.com/stencil-hq/tern/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "tern";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
