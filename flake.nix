{
  description = "NixOS configuration";

  nixConfig = {
    extra-substituters = ["https://cache.froment.software"];
    extra-trusted-public-keys = ["homelab-cache-1:ZaUHSv8slKsAKc9kd0AGI8p1HUjUumfho7ShgUVlnUg="];
  };

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2611";
    git-hooks = {
      url = "https://flakehub.com/f/cachix/git-hooks.nix/0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # socle's base (src/md/features/images.md): Determinate Nix, and bootvine's start screen
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # the toolkit the program is built on: the same commit as the ext/trame submodule (socletool check says so). An
    # input, not the submodule, for the package: a github: flake comes without its submodules
    trame = {
      url = "github:sachahjkl/trame/fa26a6e660d3f383280476fad791a969633391e5";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
    };
    # a home on any system (src/md/data/targets.md): Home Manager on its own, NixOS or not
    home-manager = {
      url = "https://flakehub.com/f/nix-community/home-manager/0.2611";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # the installer's disk (src/md/features/installer.md): a machine layer's disk becomes disko's configuration
    disko = {
      url = "https://flakehub.com/f/nix-community/disko/1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Atelier programs. Each input keeps its Nixpkgs pin to use its published packages.
    # Terminal
    ardoise.url = "github:sachahjkl/ardoise";
    # Screen capture
    cliche.url = "github:sachahjkl/cliche";
    # File manager
    classeur.url = "github:sachahjkl/classeur";
    # PDF editor
    feuille.url = "github:sachahjkl/feuille";
    # Image viewer
    galerie.url = "github:sachahjkl/galerie";
    # System monitor
    inspecteur.url = "github:sachahjkl/inspecteur";
    # Clipboard history
    papier.url = "github:sachahjkl/papier";
    # Text editor
    plume.url = "github:sachahjkl/plume";
    # Coding agent client
    tower.url = "github:sachahjkl/tower";

    # Keep Paravent's inputs so its packages match the builds published upstream.
    paravent.url = "github:sachahjkl/paravent";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    git-hooks,
    trame,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (pkgs) lib;

    # the library a managed folder's flake calls (src/md/data/configuration.md)
    socleLib = import ./nix/lib.nix {
      inherit lib;
      socle = self;
    };

    # socle's live images (nix/images.nix)
    images = import ./nix/images.nix {inherit self inputs lib;};

    inherit (trame.packages.${system}) formula;
    trameNative = trame.packages.${system}.native;

    runtime = with pkgs; [
      vulkan-loader
      mesa
      libxkbcommon
      wayland
      libx11
      libxcb
      libxcb-cursor
      fontconfig
      freetype
      dbus
      curl # (trame:http opens libcurl at run time)
    ];

    # APP_VERSION of src/version.fm
    version = let
      line = lib.findFirst (lib.hasPrefix "APP_VERSION ::") "" (lib.splitString "\n" (builtins.readFile ./src/version.fm));
    in
      builtins.head (builtins.match ''APP_VERSION :: "([^"]+)".*'' line);

    # socle, built from this tree as the release is: socletool build release.
    socle = pkgs.stdenv.mkDerivation {
      pname = "socle";
      inherit version;
      src = lib.fileset.toSource {
        root = ./.;
        # (tests/install and tests/template stay: unit tests of the program load them; the toolkit is the input's)
        fileset = lib.fileset.difference ./. (lib.fileset.unions (map lib.fileset.maybeMissing [./site ./build ./docs ./tests/demo ./tests/sample ./tests/bare ./tests/switch ./tests/vm ./tests/home ./ext/trame]));
      };
      TRAME = trame;
      TRAME_NATIVE_PREBUILT = trameNative;
      nativeBuildInputs = [formula pkgs.clang pkgs.lld pkgs.autoPatchelfHook pkgs.copyDesktopItems pkgs.removeReferencesTo];
      buildInputs = [pkgs.fontconfig pkgs.freetype pkgs.stdenv.cc.cc.lib];
      # what it opens with dlopen goes in its RUNPATH; the Vulkan driver is the system's (/run/opengl-driver)
      runtimeDependencies = runtime;
      NIX_ENFORCE_PURITY = 0;
      buildPhase = ''
        runHook preBuild
        mkdir -p build
        formula build --emit obj \
          --collection trame=$TRAME/src \
          --collection vendor=$TRAME/vendor \
          tools/socletool -o build/socletool.o
        cc -no-pie build/socletool.o -lm -ldl -lpthread -o build/socletool
        rm -f build/socletool.o
        ./build/socletool build release
        runHook postBuild
      '';
      desktopItems = [
        (pkgs.makeDesktopItem {
          name = "socle";
          desktopName = "Socle";
          genericName = "System Settings";
          comment = "NixOS configuration";
          exec = "socle";
          icon = "socle";
          categories = ["Settings" "System"];
          keywords = ["nixos" "settings" "apps" "system" "update"];
          startupWMClass = "socle";
        })
      ];
      installPhase = ''
        runHook preInstall
        # (the file itself, no wrapper: pkexec's rule names this path; git, nix and pkexec are the system's)
        install -Dm755 build/socle $out/bin/socle
        for size in 16 32 64 128 256; do
          install -Dm644 assets/logo_$size.png "$out/share/icons/hicolor/''${size}x''${size}/apps/socle.png"
        done
        install -Dm644 -t $out/share/doc/socle LICENSE README.md CHANGELOG.md
        install -Dm644 assets/pictures/popular-apps.json $out/share/doc/socle/app-icon-notices.json
        install -Dm644 assets/pictures/desktop-notices.md $out/share/doc/socle/desktop-notices.md
        # (the compiler's and the native library's store paths in debug info: kept, they would pull Formula into every system)
        remove-references-to -t ${formula} -t ${trameNative} $out/bin/socle
        runHook postInstall
      '';
      disallowedReferences = [formula trameNative];
      meta = {
        description = "NixOS configuration";
        homepage = "https://socle.froment.software/";
        license = lib.licenses.mit;
        platforms = [system];
        mainProgram = "socle";
      };
    };

    # socle for a console with no window (the minimal image runs `socle install --disk=...`, which opens none): the same
    # file, its RUNPATH without the graphics libraries. Mesa alone brings LLVM: 800 MiB in the image for a window that
    # never opens. patchelf wipes the old RUNPATH, so nix finds no reference to them; disallowedRequisites says so.
    socleConsole =
      pkgs.runCommand "socle-console-${version}" {
        inherit version;
        inherit (socle) meta;
        nativeBuildInputs = [pkgs.patchelf];
        disallowedRequisites = [pkgs.mesa pkgs.vulkan-loader pkgs.wayland pkgs.libx11 pkgs.libxcb];
      } ''
        cp -r ${socle} $out
        chmod -R u+w $out
        # Skip desktop D-Bus to keep its X11 dependency out of the console closure.
        rpath=$(patchelf --print-rpath $out/bin/socle | tr ':' '\n' |
          grep -v -e '-mesa-' -e '-vulkan-loader-' -e '-wayland-' -e '-libxkbcommon-' -e '-libx11-' -e '-libxcb' -e '-dbus-' |
          paste -sd:)
        patchelf --set-rpath "$rpath" $out/bin/socle
        # (the loader finds every library it needs: the version line is printed before any window or device)
        $out/bin/socle version > /dev/null
      '';

    preCommitCheck = git-hooks.lib.${system}.run {
      package = pkgs.prek;
      src = ./.;
      hooks = {
        alejandra.enable = true;
        deadnix.enable = true;
        statix.enable = true;
      };
    };
  in {
    lib = {inherit (socleLib) configuration;};
    nixosModules = {
      socle = import ./nix/modules {inherit self inputs;};
      default = self.nixosModules.socle;
    };
    homeModules = {
      socle = import ./nix/home {inherit self;};
      default = self.homeModules.socle;
    };
    socleTemplates = import ./nix/templates;

    packages.${system} = {
      inherit formula socle;
      trame-native = trameNative;
      socle-console = socleConsole;
      default = socle;
      # socle's live images (nix/images.nix)
      iso-desktop = self.nixosConfigurations.image-desktop.config.system.build.isoImage;
      iso-minimal = self.nixosConfigurations.image-minimal.config.system.build.isoImage;
    };
    apps.${system} = {
      default = {
        type = "app";
        program = "${socle}/bin/socle";
      };
      # the test bed: a NixOS that socle manages, in a virtual machine (nix/vm.nix); its disk is ./socle-vm.qcow2
      vm = {
        type = "app";
        program = "${self.nixosConfigurations.vm.config.system.build.vm}/bin/run-socle-vm-vm";
      };
    };
    # opt-in tests (not in checks): a virtual machine each
    legacyPackages.${system}.tests = import ./nix/tests.nix {
      inherit self inputs lib pkgs;
      inherit socleLib images;
    };
    nixosConfigurations = {
      vm = import ./nix/vm.nix {
        inherit self inputs lib;
        inherit socleLib;
      };
      inherit (images) image-desktop image-minimal;
    };
    checks.${system} =
      {
        pre-commit = preCommitCheck;
      }
      // import ./nix/checks.nix {
        inherit pkgs lib inputs;
        inherit socleLib;
      };
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      # (cargo and rustc: only needed when editing ext/trame/native locally; TRAME_NATIVE_PREBUILT reuses the built archive)
      packages = [formula] ++ (with pkgs; [clang lld cargo rustc libwebp librsvg]) ++ preCommitCheck.enabledPackages;
      buildInputs = [pkgs.fontconfig];
      shellHook =
        preCommitCheck.shellHook
        + ''
          export LD_LIBRARY_PATH=${lib.makeLibraryPath runtime}
          export TRAME_NATIVE_PREBUILT=${trameNative}
          export TRAME_TEST_LAVAPIPE=${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.x86_64.json
        '';
    };
  };
}
