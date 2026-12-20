<div align="center">

<img src="sddm/IRMB-Red-Protocol/images/arch-red.svg" width="110" alt="RED PROTOCOL">

# IR-MB // RED PROTOCOL

### Your desktop. Your protocol.

[![KDE Plasma](https://img.shields.io/badge/KDE_Plasma-6-1D99F3?style=for-the-badge&logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org/)
![QML](https://img.shields.io/badge/QML-41CD52?style=for-the-badge&logo=qt&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Version](https://img.shields.io/badge/Version-2.0.0-FF3344?style=for-the-badge)

**Cyber Minimal • Adaptive Glass • Dark Aesthetics**

[English](README.md) | [فارسی](README.fa.md)

</div>

---

## Overview

RED PROTOCOL is a dark desktop customization collection for KDE Plasma 6, combining crimson accents, cyan highlights and minimalist visual elements.

Designed to deliver a consistent desktop experience without unnecessary visual complexity.

## Preview

![desktop](screenshots/desktop.png)

![sddm](screenshots/sddm.png)

## Features

- Custom KDE Plasma 6 Global Theme
- Breeze-based Plasma Style build system
- IRMBFSociety color scheme
- Custom QML splash screen
- Optional SDDM login theme
- Three Panel Colorizer presets
- Interactive installation
- Theme file backup and recovery
- File integrity verification
- Existing installation protection

## Panel Colorizer Presets

### IR-MB Anonymous

![IR-MB Anonymous](panel-colorizer/IR-MB%20Anonymous/preview.png)

### IR-MB Blackout Islands

![IR-MB Blackout Islands](panel-colorizer/IR-MB%20Blackout%20Islands/preview.png)

### IR-MB Stealth Carbon

![IR-MB Stealth Carbon](panel-colorizer/IR-MB%20Stealth%20Carbon/preview.png)

## Components

| Component | Identifier |
|---|---|
| Global Theme | org.irmb.redprotocol |
| Plasma Style | IRMB-Red-Protocol |
| Color Scheme | IRMBFSociety |
| SDDM | IRMB-Red-Protocol |

## Requirements

- KDE Plasma 6
- Python 3
- Bash
- KDE Breeze Plasma Style

### Appearance Dependencies

- La Capitaine icon theme
- Darkly application style
- Panel Colorizer for optional panel presets
- SDDM for the optional login theme

### Tested Environment

| Component | Version |
|---|---|
| Distribution | Arch Linux |
| Desktop | KDE Plasma 6.8.4 |
| Python | 3.14.10 |
| Window Manager | KWin |

## Installation

### Method 1 — Download a Release

Download the source archive from the [Releases](https://github.com/Irmb7108/IR-MB-Red-Protocol/releases) page, extract it and open a terminal inside the project directory.

```bash
bash install.sh
```

### Method 2 — Install from Source

```bash
git clone https://github.com/Irmb7108/IR-MB-Red-Protocol.git
cd IR-MB-Red-Protocol
bash install.sh
```

Do not run the main installer as root.

### Dependency Check

```bash
python3 scripts/installer.py check
```

### Installation Preview

```bash
python3 scripts/installer.py install --dry-run
```

## Applying the Theme

Open System Settings → Colors & Themes → Global Theme and select RED PROTOCOL.

Review the available options before applying the theme to preserve your existing desktop layout.

## Backup and Recovery

Create a backup of supported IR-MB theme files:

```bash
python3 scripts/installer.py backup
```

List available backups:

```bash
python3 scripts/restore.py list
```

Start interactive recovery:

```bash
python3 scripts/restore.py restore
```

Recovery restores missing supported components without overwriting existing files.
It is not a full desktop configuration backup.

## Building and Testing

```bash
python3 scripts/installer.py build
python3 scripts/installer.py test
python3 scripts/restore.py test
```

## Design

| Color | Hex |
|---|---|
| Midnight | `#060F16` |
| Surface | `#0B1920` |
| Cyan | `#25D8DF` |
| Crimson | `#FF3344` |
| Foreground | `#DCE6EA` |

## Project Structure

```text
IR-MB-Red-Protocol/
├── color-schemes/
├── look-and-feel/
├── panel-colorizer/
├── plasma-style/
├── screenshots/
├── scripts/
├── sddm/
└── install.sh
```

## Known Limitations

- Visual results may vary depending on installed dependencies.
- Panel presets require Panel Colorizer.
- Existing theme files are not automatically overwritten.
- SDDM is an optional system-level component.
- Testing has primarily been performed on Arch Linux.

## Related Projects

- [IR-MB Network Hub](https://github.com/Irmb7108/IR-MB-Network-Hub)
- [IR-MB GitHub Profile](https://github.com/Irmb7108)

## Contributing

Issues, suggestions and improvements are welcome.

## Credits

- KDE Plasma and Breeze contributors
- Arch Linux
- Panel Colorizer contributors

## License

Component-specific license declarations are available in their respective metadata files. Third-party assets retain their original licensing terms.


---

<div align="center">

### IR-MB // RED PROTOCOL

**Hello, friend.**

Designed by [IR-MB](https://github.com/Irmb7108)

</div>
