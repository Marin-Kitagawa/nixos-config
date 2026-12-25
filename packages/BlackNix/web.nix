{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    aflplusplus
    # archivebox # python-django dep is marked as insecure
    apachetomcatscanner
    arjun
    assetfinder
    # https://github.com/NixOS/nixpkgs/issues/425333
    # boofuzz
    brakeman
    burpsuite
    caido-desktop
    cantoolz
    # chipsec
    clairvoyance
    commix
    crackql
    crlfuzz
    dalfox
    dirb
    dirstalk
    nomore403
    doona
    feroxbuster
    ffuf
    #firewalk
    gau
    ghauri
    gobuster
    gospider
    gowitness
    graphinder
    graphqlmap
    graphw00f
    hakrawler
    # honggfuzz
    httpx
    interactsh
    jaeles
    joomscan
    jsbeautifier
    jwt-hack
    katana
    kiterunner
    mdk4
    metasploit
    # https://github.com/NixOS/nixpkgs/issues/425338
    # mitm6
    mitmproxy
    mitmproxy2swagger
    mongoaudit
    monsoon
    nikto
    nosqli
    nuclei
    photon
    plecost
    psudohash
    python315Packages.arsenic
    python315Packages.httpx
    python315Packages.pyjsparser
    # https://github.com/NixOS/nixpkgs/issues/425363
    # python315Packages.scrapy
    # https://github.com/NixOS/nixpkgs/issues/308232
    # python315Packages.scrapy-deltafetch
    # python315Packages.scrapy-fake-useragent
    # python315Packages.scrapy-splash
    python315Packages.thefuzz
    radamsa
    responder
    ruler
    snallygaster
    soapui
    sqlmap
    subjs
    # swftools # Insecure
    # https://github.com/NixOS/nixpkgs/issues/425370
    # trinity
    wafw00f
    # wapiti
    webanalyze
    websploit
    wfuzz
    whatweb
    wpscan
    wuzz
    #yersinia
    zap
    zzuf
    ### payloads and wordlists
    payloadsallthethings
    seclists
  ];
}
