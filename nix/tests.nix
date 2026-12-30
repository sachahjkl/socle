# The switch and the install, tested for real in virtual machines (src/md/README.md, "The first tests"). Opt-in: each
# boots a NixOS and takes minutes. nix build .#tests.switch, nix build .#tests.install
#
# The machine is socle's test folder (tests/vm) without a desktop, managed by socle: /etc/socle is written at its
# start. In it, a person's change (the hello package) is built with nix from /etc/socle; `socle helper try` runs it;
# nobody keeps it, and systemd's timer goes back by itself; then a second try is kept, and becomes the default. The
# changed system is built on the host first: the machine has no network, and finds it in its store.
{
  self,
  inputs,
  lib,
  pkgs,
  socleLib,
  images,
}: let
  # (the test bed's folder, with the test driver's link in its code: tests/switch/custom/test.nix)
  root = ../tests/switch;
  layer = values: {
    socle = 1;
    template = "socle#minimal";
    inherit values;
  };
  common = {
    socle = {
      people.demo = {
        description = "Demo";
        admin = true;
      };
      # (the test machine has no network: no Determinate daemon to log in, no start screen to watch)
      base = {
        determinate = false;
        bootvine = false;
      };
    };
  };
  modulesOf = values:
    (socleLib.configuration {
      inputs = inputs // {socle = self;};
      inherit root;
      system = layer values;
    })
    .socleModules
    .socle-vm;
  changedValues = lib.recursiveUpdate common {socle.packages.hello = true;};
  changed =
    (inputs.nixpkgs.lib.nixosSystem {
      modules = modulesOf changedValues;
    })
    .config
    .system
    .build
    .toplevel;
  sources = let
    go = input: [input.outPath] ++ lib.concatMap go (builtins.attrValues (input.inputs or {}));
  in
    lib.unique (lib.concatMap go [self inputs.nixpkgs]);
  # (a derivation, not builtins.toFile: with lazy trees, the sources it names are virtual until a derivation needs them)
  flake = pkgs.writeText "flake.nix" ''
    {
      inputs = {
        nixpkgs.url = "path:${inputs.nixpkgs}";
        socle = {
          url = "path:${self}";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
      outputs = inputs: inputs.socle.lib.configuration {
        inherit inputs;
        root = ./.;
      };
    }
  '';
  systemJSON = builtins.toFile "system.json" (builtins.toJSON (layer common));
  changedJSON = builtins.toFile "system.json" (builtins.toJSON (layer changedValues));

  # The install: the folder of tests/install (a person's choices, as the installer writes them) installed by the
  # helper on an empty disk, then that disk started. Built on the host first, as the switch's system is.
  installRoot = ../tests/install;
  installed =
    (socleLib.configuration {
      inputs = inputs // {socle = self;};
      root = installRoot;
    })
    .nixosConfigurations
    .socle-test;
  # A home (tests/home), built and activated by its person on a NixOS that socle does not manage: Home Manager on its
  # own, as on any Linux. Built on the host first.
  homeRoot = ../tests/home;
  homeExpected =
    (socleLib.configuration {
      inputs = inputs // {socle = self;};
      root = homeRoot;
    })
    .homeConfigurations
    .ada
    .activationPackage;

  # The Desktop image, with the test driver's link, started from its ISO on UEFI as a computer starts it
  # (nixos/tests/boot.nix)
  imageISO = (images.desktopWith [({modulesPath, ...}: {imports = [(modulesPath + "/testing/test-instrumentation.nix")];})]).config.system.build.isoImage;
  imageStart = let
    qemu =
      (import (inputs.nixpkgs + "/nixos/lib/qemu-common.nix") {
        inherit lib;
        inherit (pkgs) stdenv;
      }).qemuBinary
      pkgs.qemu_test;
  in
    lib.concatStringsSep " " [
      qemu
      "-m 4096 -smp 2 -vga virtio"
      "-cdrom ${imageISO}/iso/${imageISO.name}"
      "-drive if=pflash,format=raw,unit=0,readonly=on,file=${pkgs.OVMF.firmware}"
      "-drive if=pflash,format=raw,unit=1,readonly=on,file=${pkgs.OVMF.variables}"
    ];

  # (both machines are one: the installer writes the disk that the target starts from, as nixos/tests/installer.nix)
  installDisk = {
    virtualisation = {
      diskImage = "./target.qcow2";
      # (the boot partition takes 1 GiB, the system the rest)
      diskSize = 12 * 1024;
      useEFIBoot = true;
      # (an evaluation of NixOS, and the copy of socle's source into the store, at once)
      memorySize = 6144;
      cores = 4;
    };
  };
in {
  desktop-pictures = import ./desktop-pictures.nix {inherit pkgs lib;};

  paravent = pkgs.testers.runNixOSTest {
    name = "socle-paravent";
    enableOCR = true;
    node.pkgsReadOnly = false;
    nodes.machine = {
      imports =
        (socleLib.configuration {
          inputs = inputs // {socle = self;};
          root = ../tests/bare;
          system = {
            socle = 1;
            template = "socle#paravent";
            values = {
              socle = {
                people.ada = {
                  description = "Ada Lovelace";
                  admin = true;
                };
                flathub.enable = true;
              };
              system.stateVersion = "26.11";
              users.users.ada.initialPassword = "secret1";
            };
          };
        })
        .socleModules
        .test;
      networking.hostName = lib.mkForce "machine";
      virtualisation = {
        memorySize = 4096;
        cores = 4;
        qemu.options = ["-vga none" "-device virtio-vga,xres=1280,yres=800"];
      };
    };
    testScript = ''
      from datetime import timedelta
      from shlex import quote

      def user(command: str) -> str:
          return (
              "runuser -u ada -- env XDG_RUNTIME_DIR=/run/user/$(id -u ada) "
              "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u ada)/bus " + command
          )

      machine.wait_for_unit("greetd.service", timeout=timedelta(minutes=2))
      greeter = "pgrep -u greeter -f 'paravent-shell greeter'"
      machine.wait_until_succeeds(greeter + " || pgrep -u greeter -x agreety", timeout=timedelta(minutes=2))
      if machine.execute(greeter)[0] != 0:
          machine.screenshot("greeter-fallback")
          print(machine.succeed("journalctl -b -t paravent-greeter --no-pager"))
          raise AssertionError("Paravent fell back to the text greeter")
      machine.wait_for_text("Ada Lovelace", timeout=timedelta(minutes=2))
      machine.screenshot("greeter")
      machine.send_chars("secret1")
      machine.send_key("ret")

      machine.wait_until_succeeds("pgrep -u ada -f '^([^ ]*/)?(shoji_wm|[.]shoji_wm-unwrapped)( |$)'",
                                  timeout=timedelta(minutes=2))
      machine.wait_until_succeeds("pgrep -u ada -f '^([^ ]*/)?(paravent-shell|[.]paravent-shell-wrapped)( |$)'",
                                  timeout=timedelta(minutes=2))
      machine.wait_until_succeeds(user("systemctl --user is-active graphical-session.target"),
                                  timeout=timedelta(minutes=2))
      machine.succeed("flatpak remotes --system --columns=name | grep -qx flathub")

      # Use the graphical session's environment rather than a new login shell.
      shell = "/run/current-system/sw/bin/bash --noprofile --norc -c "
      programs = "papier classeur cliche inspecteur feuille plume galerie ardoise tower"
      check_path = f"for app in {programs}; do command -v \"$app\" || exit 1; done"
      machine.succeed(user("systemd-run --user --wait --pipe --collect -- " + shell + quote(check_path)))

      machine.succeed(user("sh -c 'printf \"Atelier test window\\n\" >/tmp/socle-vm.txt'"))
      machine.succeed(user("systemd-run --user --collect -- " + shell + quote("exec plume /tmp/socle-vm.txt")))
      machine.wait_for_text("Atelier test window", timeout=timedelta(minutes=2))
      machine.screenshot("desktop")

      failed = "list-units --failed --no-legend --plain --no-pager"
      system_failed = machine.succeed("systemctl " + failed).strip()
      session_failed = machine.succeed(user("systemctl --user " + failed)).strip()
      assert not system_failed and not session_failed, f"Failed system units: {system_failed}\nFailed user units: {session_failed}"
    '';
  };

  switch = pkgs.testers.runNixOSTest {
    name = "socle-switch";
    # (the machine's Nixpkgs is its own, as on a real system: its apps accept their licences one by one)
    node.pkgsReadOnly = false;
    nodes.machine = {
      imports = modulesOf common;
      virtualisation = {
        additionalPaths = sources ++ [changed];
        writableStore = true;
      };
      nix.settings.substituters = lib.mkForce [];
      # (the framework names its machine; the folder's systems keep their own name)
      networking.hostName = lib.mkForce "machine";
      # (a test's machine cannot switch unless asked: the try goes back to it)
      system.switch.enable = true;
    };
    testScript = ''
      machine.wait_for_unit("multi-user.target")
      machine.succeed(
          "mkdir -p /etc/socle && cp -r --no-preserve=mode ${root}/. /etc/socle/",
          "cp --no-preserve=mode ${flake} /etc/socle/flake.nix",
          "cp --no-preserve=mode ${systemJSON} /etc/socle/socle/system.json",
          "cd /etc/socle && git init -q && git add -A && git -c user.name=t -c user.email=t@t commit -qm start",
      )
      before = machine.succeed("readlink -f /run/current-system").strip()

      # the person's change, built from the folder as the window does
      machine.succeed("cp --no-preserve=mode ${changedJSON} /etc/socle/socle/system.json && cd /etc/socle && git add -A")
      path = machine.succeed(
          "nix --extra-experimental-features 'nix-command flakes' build --offline --no-link --print-out-paths "
          "/etc/socle#nixosConfigurations.socle-vm.config.system.build.toplevel"
      ).strip()
      assert path == "${changed}", f"the folder built {path}, not the host's ${changed}"

      # the helper's words when it refuses: the test's log shows them
      def helper(verb):
          rc, out = machine.execute(f"socle helper {verb} 2>&1")
          print(out)
          assert rc == 0, f"socle helper {verb}: {out}"

      # a try that nobody keeps: the timer goes back by itself
      helper(f"try {path}")
      machine.succeed("test \"$(readlink -f /run/current-system)\" = " + path)
      machine.succeed("command -v hello")
      try:
          machine.wait_until_succeeds(f"test \"$(readlink -f /run/current-system)\" = {before}", timeout=180)
      except Exception:
          print(machine.execute("systemctl list-timers --all 2>&1; journalctl -u 'socle-revert*' -u 'socle-activate*' --no-pager 2>&1 | tail -60")[1])
          raise
      machine.fail("test -e /run/socle/state.json")
      # (the try never became the default; a test's machine may have no profile at all)
      machine.fail(f"test \"$(readlink -f /nix/var/nix/profiles/system)\" = {path}")

      # a try that is kept: the default from now on
      helper(f"try {path}")
      helper("keep")
      machine.succeed(f"test \"$(readlink -f /nix/var/nix/profiles/system)\" = {path}")
      machine.succeed(f"test \"$(readlink -f /run/current-system)\" = {path}")
      machine.fail("systemctl list-timers --no-legend | grep -q socle-revert")

      # a try then a revert by hand
      helper(f"try {before}")
      helper("revert")
      machine.succeed(f"test \"$(readlink -f /run/current-system)\" = {path}")

      # free space: the newest version stays, the running one with it
      machine.fail("socle helper collect 0")
      helper("collect 1")
      machine.succeed("test \"$(nix-env --list-generations -p /nix/var/nix/profiles/system | wc -l)\" = 1")
      machine.succeed(f"test -e {path}")
    '';
  };

  home = pkgs.testers.runNixOSTest {
    name = "socle-home";
    nodes.machine = {
      users.users.ada.isNormalUser = true;
      environment.systemPackages = [pkgs.git];
      nix.settings = {
        experimental-features = ["nix-command" "flakes"];
        substituters = lib.mkForce [];
      };
      virtualisation = {
        memorySize = 4096;
        additionalPaths = sources ++ [homeExpected];
      };
    };
    testScript = ''
      machine.wait_for_unit("multi-user.target")
      def ada(command):
          return machine.succeed(f"su - ada -c '{command}'")

      ada("mkdir -p ~/.config/socle && cp -r --no-preserve=mode ${homeRoot}/. ~/.config/socle/")
      ada("cp --no-preserve=mode ${flake} ~/.config/socle/flake.nix && cd ~/.config/socle && git init -q && git add -A")
      # the person's home, built from the folder as the window builds it
      path = ada("nix build --no-link --print-out-paths ~/.config/socle#homeConfigurations.\\\"ada\\\".activationPackage").strip()
      assert path == "${homeExpected}", f"the folder built {path}, not the host's ${homeExpected}"
      # its activation, as the window runs it: the person's app, socle, a version in Home Manager's profile
      ada(f"{path}/activate")
      ada("hello")
      ada("command -v socle")
      ada("test -e ~/.local/state/nix/profiles/home-manager || test -e /nix/var/nix/profiles/per-user/ada/home-manager")
      ada("test \"$(readlink -f ~/.local/state/nix/profiles/home-manager || readlink -f /nix/var/nix/profiles/per-user/ada/home-manager)\" = " + path)
    '';
  };

  # The Desktop image starts its installer: greetd, the kiosk session of sway, socle's window in it.
  image = pkgs.testers.runNixOSTest {
    name = "socle-image";
    enableOCR = true;
    nodes = {};
    testScript = ''
      import json
      import re
      from datetime import timedelta

      machine = create_machine("${imageStart}")
      sway = "SWAYSOCK=$(ls /run/user/1000/sway-ipc.*.sock) swaymsg -r -t "
      installer = "pgrep -u nixos -fx '${self.packages.${pkgs.stdenv.hostPlatform.system}.socle}/bin/socle install'"
      # Cold boot includes software rendering. Each visual check can need several OCR passes.
      startup = timedelta(minutes=3)
      interaction = timedelta(minutes=1)

      def check_incidents() -> None:
          # A new greetd session can already own the screen when the first poll succeeds.
          journal = machine.succeed("journalctl -b --no-pager -o cat _TRANSPORT=kernel + SYSLOG_IDENTIFIER=systemd-coredump + COREDUMP_COMM=socle")
          incidents = [line for line in journal.splitlines() if re.search(r"socle\[\d+\]|Process \d+ \(socle\)", line)]
          assert not incidents, "\n".join(incidents)

      def focused_installer(pid: int) -> bool:
          check_incidents()
          assert machine.succeed(installer).strip() == str(pid), f"installer {pid} exited or restarted"
          nodes = [json.loads(machine.succeed(sway + "get_tree"))]
          while nodes:
              node = nodes.pop()
              if node.get("app_id") == "socle" and node["focused"] and node["pid"] == pid:
                  return True
              nodes.extend(node["nodes"] + node["floating_nodes"])
          return False

      def keyboard_layouts() -> set[str]:
          devices = json.loads(machine.succeed(sway + "get_inputs"))
          return {device["xkb_active_layout_name"] for device in devices if device["type"] == "keyboard"}

      def open_languages(last: bool) -> bool:
          assert focused_installer(pid), f"installer {pid} lost its focused window"
          # F4 opens the focused dropdown and leaves an open list alone.
          machine.send_key("f4", delay=None)
          variants = machine.get_screen_text_variants()
          visible = any(re.search("Kingdom|Deutsch|Italiano", text) for text in variants)
          if last:
              assert visible, f"language list did not open: {variants}"
          return visible

      def applied_layout(last: bool) -> bool:
          assert focused_installer(pid), f"installer {pid} lost its focused window"
          layouts = keyboard_layouts()
          if last:
              assert layouts == {"English (UK)"}, f"expected UK keyboards, got {layouts}"
          return layouts == {"English (UK)"}

      # (a machine of create_machine outlives a failed script: it is stopped whatever happens)
      try:
          machine.start()
          machine.wait_for_unit("greetd.service")
          machine.succeed("test -d /sys/firmware/efi")
          pid = int(machine.wait_until_succeeds(installer, timeout=startup).strip())
          retry(lambda _: focused_installer(pid), timeout=startup)
          machine.wait_for_text("Welcome|United States|New_York", timeout=interaction)
          machine.screenshot("installer")
          # The second language on Welcome applies the UK keyboard to the live session.
          assert keyboard_layouts() == {"English (US)"}
          machine.send_key("tab", delay=None)
          retry(open_languages, timeout=interaction)
          machine.send_key("down", delay=None)
          machine.send_key("ret", delay=None)
          retry(applied_layout, timeout=interaction)
          # (the live user runs the helper without a password, polkit's rule for socle's action: the helper itself
          # answers, and refuses a folder that is not one)
          rc, out = machine.execute("su nixos -c 'pkexec --disable-internal-agent ${self.packages.${pkgs.stdenv.hostPlatform.system}.socle}/bin/socle helper install /nonexistent' 2>&1")
          print(out)
          assert rc != 0 and "is not a folder that socle wrote" in out, "the helper did not refuse the folder"
          assert focused_installer(pid), f"installer {pid} lost its focused window"
      finally:
          machine.crash()
    '';
  };

  flathub = pkgs.testers.runNixOSTest {
    name = "socle-flathub-offline";
    nodes.machine = {
      imports = [self.nixosModules.socle];
      socle = {
        base.enable = false;
        flathub.enable = true;
        package = null;
      };
      networking.useDHCP = false;
      virtualisation.vlans = [];
      # Use the shipped key but a local URL so even an accidental fetch cannot leave this VM.
      environment.etc."flatpak/remotes.d/flathub.flatpakrepo".source =
        lib.mkForce (pkgs.writeText "flathub.flatpakrepo"
          (lib.replaceStrings ["https://dl.flathub.org/repo/"] ["file:///tmp/flatpak-remote"] (builtins.readFile ./flathub.flatpakrepo)));
    };
    testScript = ''
      machine.wait_for_unit("multi-user.target")
      machine.succeed(
          "flatpak remotes --system --columns=name | grep -qx flathub",
          "test -s /var/lib/flatpak/repo/flathub.trustedkeys.gpg",
          "systemctl list-timers socle-flatpak-update.timer | grep -q socle-flatpak-update.timer",
      )
    '';
  };

  install = pkgs.testers.runNixOSTest {
    name = "socle-install";
    # (the installation profile sets Nixpkgs' options, which a read-only Nixpkgs refuses)
    node.pkgsReadOnly = false;
    nodes = {
      installer = {modulesPath, ...}: {
        imports = [
          installDisk
          (modulesPath + "/profiles/installation-device.nix")
        ];
        # (the installer runs from a small second disk: the target's disk is /dev/vda while it installs and after)
        virtualisation = {
          emptyDiskImages = [2048];
          rootDevice = "/dev/vdb";
          # (made at the first start, by systemd's stage 1)
          fileSystems."/".autoFormat = true;
          additionalPaths =
            sources
            ++ [
              installed.config.system.build.toplevel
              installed.config.system.build.diskoScript
            ];
        };
        environment.systemPackages = [self.packages.${pkgs.stdenv.hostPlatform.system}.socle pkgs.git];
        nix.settings = {
          experimental-features = ["nix-command" "flakes"];
          substituters = lib.mkForce [];
        };
        hardware.enableAllFirmware = lib.mkForce false;
      };
      target = {
        imports = [installDisk];
        virtualisation = {
          useBootLoader = true;
          useDefaultFilesystems = false;
          efi.keepVariables = false;
          # (never used: the target starts from what the installer wrote)
          fileSystems."/" = {
            device = "/dev/disk/by-label/this-is-not-real";
            fsType = "ext4";
          };
        };
      };
    };
    testScript = ''
      installer.start()
      installer.wait_for_unit("multi-user.target")
      installer.succeed(
          "mkdir -p /tmp/folder && cp -r --no-preserve=mode ${installRoot}/. /tmp/folder/",
          "cp --no-preserve=mode ${flake} /tmp/folder/flake.nix",
          "nix flake lock path:/tmp/folder",
      )

      # an install that stops after the format (a module that breaks the system, not the disk's script) leaves /mnt
      # free: the next try starts again
      installer.succeed(
          "cp -r /tmp/folder /tmp/broken && mkdir -p /tmp/broken/custom",
          "echo '{ environment.etc.broken.text = throw \"broken on purpose\"; }' > /tmp/broken/custom/broken.nix",
      )
      # (an hour at most: a whole system built in a machine on a busy host passes the driver's 900 s)
      rc, out = installer.execute("socle helper install /tmp/broken 2>&1 | grep -v '^@nix {\"action\":\"\\(start\\|stop\\|result\\)\"' ; exit ''${PIPESTATUS[0]}", timeout=3600)
      assert rc != 0 and "@socle Build" in out and "broken on purpose" in out, f"the broken folder did not stop at its build (exit {rc}):\n{out[-4000:]}"
      installer.fail("findmnt /mnt")

      # (nix's messages kept, its progress left out)
      rc, out = installer.execute("socle helper install /tmp/folder 2>&1 | grep -v '^@nix {\"action\":\"\\(start\\|stop\\|result\\)\"' ; exit ''${PIPESTATUS[0]}", timeout=3600)
      print(out)
      assert rc == 0, "socle helper install failed"
      for step in ["Check", "Disk", "Folder", "Hardware", "Build", "Install", "Done"]:
          assert f"@socle {step}" in out, f"the install did not say {step}"

      installer.succeed(
          "git -C /mnt/etc/socle log --format=%s | grep -qx 'Install from socle#minimal'",
          "test -z \"$(git -C /mnt/etc/socle status --porcelain)\"",
      )
      installer.succeed("umount -R /mnt", "sync")
      installer.shutdown()

      # the installed disk, started by its own boot loader
      target.state_dir = installer.state_dir
      target.start()
      target.wait_for_unit("multi-user.target")
      target.succeed(
          "test -e /boot/loader/loader.conf",
          "test \"$(readlink -f /run/current-system)\" = ${installed.config.system.build.toplevel}",
          "test \"$(findmnt -no FSTYPE /)\" = btrfs",
          "id -nG ada | grep -qw wheel",
          "test \"$(stat -c %G /etc/socle)\" = wheel",
          "git -C /etc/socle log --format=%s | grep -qx 'Install from socle#minimal'",
      )

      # a takeover of this machine: its boot loader found on its boot partition (systemd-boot: the base's, nothing
      # written), its hardware read, its people kept
      target.succeed(
          "mv /etc/socle /root/installed && mkdir /etc/socle",
          "socle helper init socle#minimal 2>&1",
          "test -e /etc/socle/hosts/socle-test/hardware.nix",
          "! grep -q grub /etc/socle/socle/hosts/socle-test.json",
          "grep -q '\"ada\"' /etc/socle/socle/system.json",
      )
    '';
  };
}
