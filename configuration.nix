# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{pkgs, inputs, ...}: {
  imports = [
    # Include the results of the hardware scan.
    ./bluetooth.nix
    ./docker.nix
    ./firewall.nix
    ./flatpak.nix
    ./fonts.nix
    ./kernel.nix
    ./nix-helper.nix
    ./nvidia.nix
    ./packages/packages.nix
    ./qt.nix
    ./secrets.nix
    ./services.nix
    /etc/nixos/hardware-configuration.nix
    #./user.nix
  ];

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.irelia = {
    isNormalUser = true;
    description = "Irelia";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
    packages = with pkgs; [
      kdePackages.kate
      #  thunderbird
    ];
  };
  #  users.users.work = {
  #    isNormalUser = true;
  #    description = "Work";
  #    extraGroups = [ "networkmanager" "wheel" "docker" ];
  #    shell = pkgs.nushell;
  #  };
  users.defaultUserShell = pkgs.zsh;

  programs = {
    firefox = {
      enable = false;
    };
    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    mtr = {
      enable = true;
    };
    gnupg = {
      agent = {
        enable = true;
        pinentryPackage = pkgs.pinentry-qt;
        enableSSHSupport = true;
      };
    };
    keyko = {
      enable = true;
      autostart = true;
    };
  };
  # Install firefox.

  # Optimize store automatically and automatically collect garbage
  nix = {
    optimise = {
      automatic = true;
    };
    settings = {
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "daily";
    };
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
      allowAliases = true;
      # Python 3.15 packages pull jedi/aiounittest via test inputs; they are marked unsupported in nixpkgs
      problems.handlers.jedi.unsupportedPython = "ignore";
      problems.handlers.aiounittest.unsupportedPython = "ignore";
    };
    overlays = [
      (final: prev: {
        sudo = prev.sudo.override {
          withInsults = true;
        };
      })

      (self: super: {
        # Track the community-maintained flake that follows upstream rustyfiles releases.
        rustyfiles = inputs.rustyfiles.packages.${super.stdenv.hostPlatform.system}.default;
        # Prism is built from its upstream source tracked as a flake input.
        prism = super.callPackage ./pkgs/web_internet/prism.nix {
          src = inputs.prism.outPath;
        };
        # Tern uses the signed release manifest to resolve version and asset hash.
        tern = super.callPackage ./pkgs/terminals/tern.nix {
          manifest = inputs.ternManifest;
          icon = inputs.ternIcon;
        };
        # gumcp is the resumable, gum-styled cp replacement, versioned with niv
        # in pkgs/nix/sources.json (update with `niv update gumcp` in pkgs/).
        gumcp = super.callPackage ./pkgs/terminals/gumcp.nix {};
      })

      (self: super:
        let
          python315PackageOverrides = pySelf: pySuper: {
            # nixpkgs disables jedi on 3.15; its sandbox tests fail, but it
            # builds fine and is only pulled in by test dependencies.
            jedi = pySuper.jedi.overridePythonAttrs (old: {doCheck = false;});
            # test-only packages with Python 3.15 test failures
            aiounittest = pySuper.aiounittest.overridePythonAttrs (old: {doCheck = false;});
            pytest-subprocess = pySuper.pytest-subprocess.overridePythonAttrs (old: {doCheck = false;});
            twisted = pySuper.twisted.overridePythonAttrs (old: {doCheck = false;});
            # abi3 wheel tests expect the old suffix on Python 3.15
            scikit-build-core = pySuper.scikit-build-core.overridePythonAttrs (old: {doCheck = false;});
            # flaky / environment-dependent tests on Python 3.15; optional
            # array/dataframe imports are not on the import-check path
            dask = pySuper.dask.overridePythonAttrs (old: {
              doCheck = false;
              pythonImportsCheck = ["dask" "dask.bag" "dask.bytes" "dask.diagnostics"];
            });
            websockets = pySuper.websockets.overridePythonAttrs (old: {doCheck = false;});
            # Django 5.2's suite asserts Python <3.15 annotation/argparse/test behavior
            django = pySuper.django.overridePythonAttrs (old: {doCheck = false;});
            # its Django settings loader uses the removed importlib loader protocol
            pytest-django = pySuper.pytest-django.overridePythonAttrs (old: {doCheck = false;});
            # pyo3 0.26 only advertises support through Python 3.14
            jellyfish = pySuper.jellyfish.overridePythonAttrs (old: {
              env = (old.env or {}) // {PYO3_USE_ABI3_FORWARD_COMPATIBILITY = "1";};
            });
          };
          # netexec overrides packageOverrides for its pinned impacket; merge
          # our test fixes back in so they are not lost.
          python315ForNetexec = self.python315 // {
            override = args:
              self.python315.override (args // {
                packageOverrides = pySelf: pySuper:
                  let
                    base = python315PackageOverrides pySelf pySuper;
                    extra = (args.packageOverrides or (_: _: {})) pySelf pySuper;
                  in
                  base // extra;
              });
          };
        in {
        libsoup = super.libsoup_2_4;
        # Keep the configured Python toolchain on the latest stable Python.
        # Override the package set for test fixes while keeping the interpreter
        # itself bit-identical to nixpkgs' cached build.
        python315 = (super.python315.override {
          packageOverrides = python315PackageOverrides;
        }) // {
          # sphinx 9.2 resolves html_search_scorer relative to the source root
          doc = super.python315.doc.overrideAttrs (oldDoc: {
            postPatch = (oldDoc.postPatch or "") + ''
              substituteInPlace Doc/conf.py --replace-fail \
                'tools/static/search_scorer.js' 'Doc/tools/static/search_scorer.js'
            '';
          });
        };
        python315Packages = self.python315.pkgs;
        # clairvoyance's test dependency aiounittest is marked unsupported on Python 3.14+
        clairvoyance = super.clairvoyance.override {python3 = self.python315;};
        # nixpkgs pins netexec to Python 3.12; use the system Python 3.15 instead
        netexec = super.netexec.override {python312 = python315ForNetexec;};
        # acquire's dependency dissect-target does not support Python 3.14+ yet
        acquire = super.python313Packages.acquire;
        # nixpkgs marks semgrep broken with mcp >= 2; pin it back to mcp 1.x for whispers
        whispers = self.python315Packages.toPythonApplication (
          self.python315Packages.whispers.override {
            semgrep =
              (self.python315Packages.semgrep.override {mcp = self.python315Packages.mcp_1;}).overridePythonAttrs
              (old: {pythonRelaxDeps = (old.pythonRelaxDeps or []) ++ ["tomli"];});
          }
        );
        # its wheel metadata reports 0.4b0 while nixpkgs declares 0.4
        ntlmrecon = (super.callPackage (super.path + "/pkgs/by-name/nt/ntlmrecon/package.nix") {
          python3 = self.python315;
        }).overridePythonAttrs (old: {
          dontCheckPythonMetadata = true;
        });
        # nixpkgs renames the app to uefi-firmware-parser but its metadata is uefi_firmware
        uefi-firmware-parser = (super.callPackage (super.path + "/pkgs/by-name/ue/uefi-firmware-parser/package.nix") {
          python3Packages = self.python315Packages;
        }).overrideAttrs (old: {
          dontCheckPythonMetadata = true;
        });
        # nixpkgs's findpython is newer than poetry's declared upper bound
        poetry = (super.callPackage (super.path + "/pkgs/by-name/po/poetry/package.nix") {
          python3 = self.python315;
        }).overridePythonAttrs (old: {
          pythonRelaxDeps = (old.pythonRelaxDeps or []) ++ ["findpython"];
        });
        # sherlock installs its source tree directly without wheel metadata
        sherlock = (super.callPackage (super.path + "/pkgs/by-name/sh/sherlock/package.nix") {
          python3 = self.python315;
        }).overridePythonAttrs (old: {
          dontCheckPythonMetadata = true;
        });
        # hid-parser requires flit_core <4, but builds and passes its tests with 4.x
        solaar = super.solaar.override {
          python3Packages = self.python315Packages.overrideScope (pySelf: pySuper: {
            hid-parser = pySuper.hid-parser.overridePythonAttrs (old: {
              pypaBuildFlags = (old.pypaBuildFlags or []) ++ ["--skip-dependency-check"];
            });
          });
        };
      })
    ];
  };

  # Allow unfree packages
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    #  wget
  ];

  environment.variables = {
    # This will become a global environment variable
    "QT_STYLE_OVERRIDE" = "kvantum";
    "NIXOS_OZONE_WL" = "1";
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.

  security.sudo = {
    extraConfig = ''
      Defaults pwfeedback
      Defaults insults
      Defaults env_reset
    '';
  };

  powerManagement = {
    powertop.enable = true;
    cpuFreqGovernor = "performance";
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?
  programs.zsh.enable = true;
  # programs.seahorse.enable = true;
  programs.dconf.enable = true;
  programs.nix-ld.enable = true;
  # OpenCode Desktop can launch runtime-downloaded browser/office engines.
  programs.nix-ld.libraries = pkgs.opencode-desktop.passthru.nixLdLibraries;
}
