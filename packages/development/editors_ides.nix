{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    zed-editor
    emacs
    opencode-desktop
  ];
}
