{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    rustyfiles
    yazi
  ];
}
