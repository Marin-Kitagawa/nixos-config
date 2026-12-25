{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    python315
    python315Packages.pip
  ];
}
