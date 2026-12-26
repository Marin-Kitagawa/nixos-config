{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    gumcp
    xcp
  ];
}
