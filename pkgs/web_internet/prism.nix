{
  lib,
  rustPlatform,
  cargo-tauri,
  importNpmLock,
  nodejs_24,
  pkg-config,
  wrapGAppsHook3,
  ffmpeg,
  yt-dlp,
  deno,
  aws-lc,
  sqlite,
  libayatana-appindicator,
  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  glib,
  gdk-pixbuf,
  cairo,
  pango,
  dbus,
  openssl,
  glib-networking,
  src,
}:
let
  version = (builtins.fromTOML (builtins.readFile (src + "/Cargo.toml"))).workspace.package.version;

  extensionNodeModules = importNpmLock.buildNodeModules {
    npmRoot = src + "/extension";
    nodejs = nodejs_24;
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "prism";
  inherit version src;

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = src + "/Cargo.lock";
  };

  npmDeps = importNpmLock {
    npmRoot = src + "/app";
  };
  npmRoot = "app";
  npmConfigHook = importNpmLock.npmConfigHook;

  cargoRoot = null;
  buildAndTestSubdir = "app/src-tauri";
  tauriBundleType = "deb";
  doCheck = false;

  nativeBuildInputs = [
    cargo-tauri.hook
    importNpmLock.npmConfigHook
    nodejs_24
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    # cargo-tauri's default crate overrides use the system aws-lc and sqlite.
    aws-lc
    sqlite
    libayatana-appindicator
    webkitgtk_4_1
    gtk3
    libsoup_3
    glib
    gdk-pixbuf
    cairo
    pango
    dbus
    openssl
    glib-networking
  ];

  postPatch = ''
    # libappindicator-sys dlopens the tray library at runtime; point it at the Nix store.
    substituteInPlace $cargoDepsCopy/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  preFixup = ''
    # Prism discovers its video tools on PATH.
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ ffmpeg yt-dlp deno ]})
  '';

  preBuild = ''
    cp -a ${extensionNodeModules}/node_modules extension/node_modules
    npm run build --prefix extension
    node scripts/build-sidecar.mjs
  '';

  meta = {
    description = "Fast multi-connection download manager with browser integration";
    homepage = "https://github.com/FortoGraphy/prism-download-manager";
    license = lib.licenses.mit;
    mainProgram = "prism";
    platforms = lib.platforms.linux;
  };
})
