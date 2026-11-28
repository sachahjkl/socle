type: Changed

**Smaller install images**: the Minimal image is 210 MB smaller (1.49 GB): it no longer carries the graphics libraries that only a window needs. Both images are 41 MB smaller: they no longer carry a copy of nixpkgs, which the installer reads from the network.
