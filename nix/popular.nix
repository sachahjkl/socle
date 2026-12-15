# The apps that the Apps page shows first (apps.md, "What the page shows first"): their attribute in Nixpkgs, their name,
# what they do, their category. The version and the licence come from the locked Nixpkgs (lib.nix, socleInfo).
[
  {
    attr = "firefox";
    flathub = "org.mozilla.firefox";
    name = "Firefox";
    about = "Browse the web";
    category = "Internet";
  }
  {
    attr = "chromium";
    flathub = "org.chromium.Chromium";
    name = "Chromium";
    about = "Browse the web, Google's engine";
    category = "Internet";
  }
  {
    attr = "thunderbird";
    flathub = "org.mozilla.Thunderbird";
    name = "Thunderbird";
    about = "Mail, calendars and contacts";
    category = "Internet";
  }
  {
    attr = "signal-desktop";
    flathub = "org.signal.Signal";
    icon_terms = "https://signal.org/brand/";
    icon_skip = "Signal requires permission to use its logo outside the published permitted uses.";
    name = "Signal";
    about = "Private messages and calls";
    category = "Internet";
  }
  {
    attr = "telegram-desktop";
    flathub = "org.telegram.desktop";
    name = "Telegram";
    about = "Messages and channels";
    category = "Internet";
  }
  {
    attr = "discord";
    flathub = "com.discordapp.Discord";
    icon_terms = "https://discord.com/branding";
    icon_skip = "Discord limits use without permission to its published brand guidelines, which do not cover this app list.";
    name = "Discord";
    about = "Voice, video and text with friends";
    category = "Internet";
  }
  {
    attr = "libreoffice";
    flathub = "org.libreoffice.LibreOffice";
    name = "LibreOffice";
    about = "Documents, spreadsheets and slides";
    category = "Office";
  }
  {
    attr = "onlyoffice-desktopeditors";
    flathub = "org.onlyoffice.desktopeditors";
    name = "ONLYOFFICE";
    about = "Documents in Microsoft's formats";
    category = "Office";
  }
  {
    attr = "obsidian";
    flathub = "md.obsidian.Obsidian";
    name = "Obsidian";
    about = "Notes linked to each other";
    category = "Office";
  }
  {
    attr = "obs-studio";
    flathub = "com.obsproject.Studio";
    name = "OBS Studio";
    about = "Record and stream the screen, a camera and sound";
    category = "Video and sound";
  }
  {
    attr = "vlc";
    flathub = "org.videolan.VLC";
    name = "VLC";
    about = "Play any video and any sound";
    category = "Video and sound";
  }
  {
    attr = "mpv";
    flathub = "io.mpv.Mpv";
    name = "mpv";
    about = "A small video player driven by the keyboard";
    category = "Video and sound";
  }
  {
    attr = "kdePackages.kdenlive";
    flathub = "org.kde.kdenlive";
    name = "Kdenlive";
    about = "Edit videos: tracks, transitions, titles, effects";
    category = "Video and sound";
  }
  {
    attr = "shotcut";
    flathub = "org.shotcut.Shotcut";
    name = "Shotcut";
    about = "Edit videos, from a clip to a film";
    category = "Video and sound";
  }
  {
    attr = "audacity";
    flathub = "org.audacityteam.Audacity";
    name = "Audacity";
    about = "Record and edit sound";
    category = "Video and sound";
  }
  {
    attr = "spotify";
    flathub = "com.spotify.Client";
    icon_terms = "https://www.spotify.com/us/legal/end-user-agreement/";
    icon_skip = "Spotify's app terms do not grant rights to the logo. The developer design licence covers Spotify integrations.";
    name = "Spotify";
    about = "Music and podcasts";
    category = "Video and sound";
  }
  {
    attr = "krita";
    flathub = "org.kde.krita";
    name = "Krita";
    about = "Paint and draw";
    category = "Graphics";
  }
  {
    attr = "gimp3";
    flathub = "org.gimp.GIMP";
    name = "GIMP";
    about = "Edit photos and pictures";
    category = "Graphics";
  }
  {
    attr = "inkscape";
    flathub = "org.inkscape.Inkscape";
    name = "Inkscape";
    about = "Draw vector pictures";
    category = "Graphics";
  }
  {
    attr = "darktable";
    flathub = "org.darktable.Darktable";
    name = "darktable";
    about = "Develop and sort raw photos";
    category = "Graphics";
  }
  {
    attr = "blender";
    flathub = "org.blender.Blender";
    name = "Blender";
    about = "Model, animate and render in 3D";
    category = "Graphics";
  }
  {
    attr = "steam";
    flathub = "com.valvesoftware.Steam";
    icon_terms = "https://partner.steamgames.com/doc/marketing/branding";
    icon_skip = "Valve requires approved artwork and attribution with the registered mark. The AppStream icon has no registered mark.";
    name = "Steam";
    about = "Games and their store";
    category = "Games";
  }
  {
    attr = "prismlauncher";
    flathub = "org.prismlauncher.PrismLauncher";
    name = "Prism Launcher";
    about = "Minecraft, its versions and its mods";
    category = "Games";
  }
  {
    attr = "supertuxkart";
    flathub = "net.supertuxkart.SuperTuxKart";
    name = "SuperTuxKart";
    about = "Kart races for the whole family";
    category = "Games";
  }
  {
    attr = "lutris";
    flathub = "net.lutris.Lutris";
    name = "Lutris";
    about = "Games from every store in one place";
    category = "Games";
  }
  {
    attr = "vscode";
    flathub = "com.visualstudio.code";
    icon_terms = "https://code.visualstudio.com/brand";
    icon_skip = "Microsoft's brand guidelines say not to use the app icon.";
    name = "VS Code";
    about = "Edit code";
    category = "Development";
  }
  {
    attr = "zed-editor";
    flathub = "dev.zed.Zed";
    name = "Zed";
    about = "A fast editor for code";
    category = "Development";
  }
  {
    attr = "git";
    icon_source = "https://git-scm.com/images/logos/downloads/Git-Icon-1788C.svg";
    icon_license = "CC BY 3.0 Unported — Git Logo by Jason Long";
    icon_terms = "https://git-scm.com/community/logos";
    name = "Git";
    about = "Keep the history of files";
    category = "Development";
  }
  {
    attr = "keepassxc";
    flathub = "org.keepassxc.KeePassXC";
    name = "KeePassXC";
    about = "Keep your passwords in one safe file";
    category = "Tools";
  }
  {
    attr = "gparted";
    icon_source = "https://raw.githubusercontent.com/GNOME/gparted/master/data/icons/hicolor_apps_scalable_gparted.svg";
    icon_license = "GPL-2.0 (labelled in the upstream SVG metadata)";
    name = "GParted";
    about = "Arrange the partitions of a disk";
    category = "Tools";
  }
]
