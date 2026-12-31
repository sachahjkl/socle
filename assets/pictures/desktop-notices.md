# Desktop artwork

The previews show the named desktop environments. They do not imply endorsement. Each embedded JPEG is a 400 × 250
copy of a full 1280 × 800 frame. See [Driving the window](../../docs/development.md#driving-the-window) for the VM
commands. The wallpaper licences apply to the parts of each preview that show the wallpaper.

| Preview | Capture and wallpaper |
| --- | --- |
| `paravent-modus.jpg` | Froment Software's Modus desktop (named Kernel at that revision) from Paravent's `control-panel-scroll.webp`. The built-in [Kernel wallpaper](https://github.com/sachahjkl/paravent/blob/61e826b2eb7954df3ce52ca3a2580462f527ed28/shell/assets/kernel/wallpaper.svg) is original Paravent artwork from the [MIT-licensed project](https://github.com/sachahjkl/paravent/blob/61e826b2eb7954df3ce52ca3a2580462f527ed28/LICENSE). |
| `plasma-desktop.jpg` | Socle's Plasma 6.8.4 VM capture with Dolphin and Breeze Dark. [Hanabi](https://invent.kde.org/plasma/breeze/-/tree/v6.8.4/wallpapers/Next) by Krystian Zajdel, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The desktop shows the dark variant and crops it to the display. |
| `gnome-desktop.jpg` | Socle's GNOME 51 VM capture with Files and the dark appearance. [Adwaita dark](https://github.com/GNOME/gnome-backgrounds/blob/51.0.1/backgrounds/adwaita-d.jxl) by Jakub Steiner, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The desktop crops it to the display. |
| `cosmic-desktop.jpg` | Socle's COSMIC 1.11.0 VM capture with Settings and the dark appearance. [Orion Nebula](https://esahubble.org/news/heic0601/) by NASA, ESA, M. Robberto (STScI/ESA) and the Hubble Space Telescope Orion Treasury Project Team. The [COSMIC wallpaper sources](https://github.com/pop-os/cosmic-wallpapers/tree/epoch-1.11.0#sources) link to the [HubbleSite terms](https://hubblesite.org/copyright). Nixpkgs lists this copy as public domain. The desktop crops it to the display. |

## Logos and marks

- **Paravent:** The app embeds Paravent's mark from `assets/logo.svg` under the upstream MIT licence.
- **Plasma and KDE:** The [KDE artwork page](https://kde.org/stuff/clipart/) supplies the unmodified
  [Plasma PNG](https://kde.org/stuff/clipart/logo/plasma-logo-colorful-128x128.png) and
  [KDE PNG](https://kde.org/stuff/clipart/logo/kde-logo-white-blue-rounded-128x128.png).
  KDE states that its logo can identify KDE itself. Copying is subject to the LGPL and branding to its trademark
  licence. The Plasma mark identifies Plasma. The KDE mark identifies the maker. The cards keep padding around both.
- **GNOME®:** The [GNOME Foundation terms](https://foundation.gnome.org/trademark-and-logo/) require written permission
  for third-party use of the logo. Socle uses a neutral [Lucide](https://lucide.dev/license) panel icon.
- **COSMIC™:** [System76's trademark policy](https://github.com/pop-os/cosmic-epoch/blob/master/TRADEMARK.md) permits
  referential use. Socle renders the neutral and white gradient marks from the
  [official brand kit](https://github.com/system76/brand/tree/02d9c8c3f7de8fe4318ca3d5b3d8167077ee841a/COSMIC%20branding).
  The PNG files preserve the colours and proportions. The mark is 96 pixels wide on a 128-pixel transparent canvas
  so that it has clear space and appears at the same size as the other marks in the app.

## Service and application artwork

- **Flathub:** The [Flathub team mini logo](https://github.com/flathub/website/blob/main/frontend/public/img/logo/flathub-logo-mini.svg)
  declares [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The embedded `flathub.png` is a
  128-pixel rendition with a neutral background, under the same licence.
- **Atelier and Froment Software:** `atelier.png` and `froment.png` come from Atelier's Froment Software artwork.
  The current source record does not give a revision or a separate artwork licence.
- **Atelier program marks:** `atelier-programs.png` combines the `assets/logo_64.png` images of
  [Papier](https://github.com/sachahjkl/papier), [Classeur](https://github.com/sachahjkl/classeur),
  [Cliche](https://github.com/sachahjkl/cliche), [Inspecteur](https://github.com/sachahjkl/inspecteur),
  [Feuille](https://github.com/sachahjkl/feuille), [Plume](https://github.com/sachahjkl/plume),
  [Galerie](https://github.com/sachahjkl/galerie), [Ardoise](https://github.com/sachahjkl/ardoise) and
  [Tower](https://github.com/sachahjkl/tower). Their project repositories carry MIT licences. The current source
  record does not give the artwork revisions or separate terms for the marks.
- **Popular apps:** The icon inventory in `popular-apps.json` records each icon's source and known terms.
  A negative cell means the icon is absent from `popular-apps.png`. Socle rasterizes the Git logo by Jason Long
  ([CC BY 3.0 Unported](https://creativecommons.org/licenses/by/3.0/)) and the GParted SVG for the sheet.
  The project licence fields describe the applications. They do not establish artwork licences.
