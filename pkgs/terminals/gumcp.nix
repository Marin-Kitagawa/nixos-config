{
  lib,
  buildGoModule,
}:
let
  sources = import ../nix/sources.nix;
  src = sources.gumcp.outPath;
  version = lib.strings.trim (builtins.readFile (src + "/VERSION"));
in
buildGoModule rec {
  pname = "gumcp";
  inherit version src;

  # Go dependencies are vendored in the gumcp repository.
  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.version=${version}"
  ];

  meta = {
    description = "Beautiful resumable cp replacement built with Charm's gum and Bubble Tea";
    homepage = "https://github.com/Marin-Kitagawa/gumcp";
    license = lib.licenses.mit;
    mainProgram = "gumcp";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
