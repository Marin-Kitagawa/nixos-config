{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    amass
    clamav
    cryptsetup
    ddrescue
    exploitdb
    ext4magic
    extundelete
    foremost
    fwbuilder
    ghidra
    netsniff-ng
    python315Packages.impacket
    recoverjpeg
    sleuthkit
    # wapiti
    wireshark
    zap
  ];
}
