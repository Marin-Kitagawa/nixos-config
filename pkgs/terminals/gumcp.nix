{
  lib,
  buildGoModule,
  src,
  version ? "0.1.1",
}:
buildGoModule rec {
  pname = "gumcp";
  inherit version src;

  vendorHash = "sha256-wKz23q89r7HHQ4gh0ZpPqpJCKfK7KzZfjwhDjFoX6Y4=";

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
