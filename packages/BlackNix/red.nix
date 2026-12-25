{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    adenum
    amass
    # django deps of archivebox is tagged as insecure
    # archivebox
    arp-scan
    bettercap
    bloodhound-ce
    bloodhound-py
    # https://github.com/NixOS/nixpkgs/issues/425333
    # boofuzz
    brutespray
    burpsuite
    caido-desktop
    # cameradar # broken
    certipy
    certsync
    cewl
    cfr
    checksec
    clairvoyance
    coercer
    commix
    dirb
    dive
    dnsenum
    dnsmasq
    dnsrecon
    dnstracer
    dnstwist
    dnsx
    # https://github.com/NixOS/nixpkgs/issues/468669
    # dsniff
    # https://github.com/NixOS/nixpkgs/issues/425350
    # dublin-traceroute
    edb
    enum4linux
    enum4linux-ng
    ettercap
    evil-winrm
    exploitdb
    fcrackzip
    feroxbuster
    ffuf
    fierce
    # https://github.com/NixOS/nixpkgs/issues/425366
    # findomain
    #firewalk
    fping
    freerdp
    fscan
    gau
    gdb
    gdbgui
    geoip
    ghauri
    ghidra
    git-hound
    gitleaks
    go-cve-search
    gobuster
    gomapenum
    gospider
    gowitness
    # https://github.com/NixOS/nixpkgs/issues/425346
    # gpredict
    graphinder
    graphqlmap
    graphw00f
    hashcat
    hashcat-utils
    hashpump
    hcxdumptool
    # https://github.com/NixOS/nixpkgs/issues/425348
    # hopper
    hping
    httprobe
    httpx
    ike-scan
    john
    johnny
    # https://github.com/NixOS/nixpkgs/issues/425402
    # jpexs # It needs openjdk to be built and takes a lot of time. Probably no worth to keep
    # https://github.com/NixOS/nixpkgs/issues/425343
    # junkie
    jwt-hack
    katana
    kerbrute
    kismet
    kiterunner
    # Marked as broken
    # klee
    # https://github.com/NixOS/nixpkgs/issues/425336
    # kube-hunter
    ldapdomaindump
    # ldeep
    # https://github.com/NixOS/nixpkgs/issues/425358
    # libtins
    ligolo-ng
    macchanger
    # https://github.com/NixOS/nixpkgs/issues/425353
    # maigret
    maltego
    mapcidr
    masscan
    medusa
    metabigor
    metasploit
    # https://github.com/NixOS/nixpkgs/issues/425338
    # mitm6
    mitmproxy
    mtr
    # https://github.com/NixOS/nixpkgs/issues/425354
    # ncrack
    netdiscover
    netexec
    nfdump
    ngrep
    nikto
    nmap
    nosqli
    ntlmrecon
    nuclei
    pdfcrack
    powersploit
    proxmark3
    psudohash
    pwnat
    pwncat
    # https://github.com/NixOS/nixpkgs/issues/425357
    # python315Packages.angrop
    python315Packages.certipy-ad
    python315Packages.dnspython
    python315Packages.httpx
    python315Packages.impacket
    python315Packages.ldapdomaindump
    python315Packages.minidump
    python315Packages.minikerberos
    python315Packages.myjwt
    # python315Packages.patator # marked as broken
    python315Packages.pypykatz
    # https://github.com/NixOS/nixpkgs/issues/425342
    # python315Packages.rfcat
    python315Packages.ropper
    python315Packages.scapy
    # https://github.com/NixOS/nixpkgs/issues/425363
    # python315Packages.scrapy
    # https://github.com/NixOS/nixpkgs/issues/308232
    # python315Packages.scrapy-deltafetch
    # python315Packages.scrapy-fake-useragent
    # python315Packages.scrapy-splash
    python315Packages.shodan
    python315Packages.thefuzz
    # https://github.com/NixOS/nixpkgs/issues/425365
    # python315Packages.uncompyle6
    radare2
    redsocks
    responder
    # https://github.com/NixOS/nixpkgs/issues/466575
    # retdec
    rita
    rizin
    rizinPlugins.rz-ghidra
    # https://github.com/NixOS/nixpkgs/issues/425369
    # routersploit
    sherlock
    # smbmap
    snmpcheck
    snort
    snscrape
    snyk
    soapui
    socat
    social-engineer-toolkit
    sqlmap
    ssh-mitm
    ssldump
    sslscan
    sslsplit
    stunnel
    subfinder
    # swftools # Insecure
    sysdig
    tcpdump
    tcpflow
    tcpreplay
    tcptraceroute
    tfsec
    thc-hydra
    theharvester
    tor
    traceroute
    # https://github.com/NixOS/nixpkgs/issues/425370
    # trinity
    trivy
    # qtwebengine deps is insecure
    # vivisect
    wafw00f
    wfuzz
    whatweb
    wifite2
    wireshark
    wpscan
    #yersinia
    zap
    # https://github.com/NixOS/nixpkgs/issues/425374
    # zeek
    zgrab2
    zmap
    zssh
    # https://github.com/NixOS/nixpkgs/issues/429836
    # zzuf
    ### payloads and wordlists
    payloadsallthethings
    seclists
  ];
}
