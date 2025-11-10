
# 🎯 Digital Dakwah Superfile - Proxmox Edition

[![Organization](https://img.shields.io/badge/org-iampowerangers-blue)](https://github.com/iampowerangers)
[![Branch](https://img.shields.io/badge/branch-digitaldakwah-green)](https://github.com/iampowerangers/superfile/tree/digitaldakwah)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Status](https://img.shields.io/badge/status-production--ready-brightgreen)](https://github.com/iampowerangers/superfile)

Custom build of [Superfile](https://github.com/yorukot/superfile) optimized for **Proxmox LXC** environments by **Digital Dakwah** infrastructure team.

---

## ✨ Features

### 🎨 Pre-configured for Productivity
- **Catppuccin Theme**: Beautiful mocha theme as default
- **Vim Hotkeys**: j/k/h/l navigation pre-configured  
- **bat Integration**: Syntax highlighting out of the box
- **Auto-update Disabled**: Enterprise-stable configuration

### 🛠️ Proxmox Integration
Seven custom helper scripts for container management:

| Script | Description |
|---|---|
| `pve-status` | Real-time infrastructure dashboard |
| `pct-enter` | Quick LXC container access |
| `mount-status` | Filesystem and mount monitor |
| `vm-list` | Virtual machine overview |
| `spf-help` | Digital Dakwah custom help |
| `spf-cheatsheet` | Quick reference guide |
| `verify-superfile` | 81-test verification suite |

### 📦 Optimized Installation
- Minimal footprint: ~135MB total (saved 861MB!)
- Single-command deployment
- Automatic dependency installation
- Pre-tested on Debian 12 / Ubuntu 24.04 LXC

---

## 🚀 Quick Install

### One-Line Installation

git clone -b digitaldakwah https://github.com/iampowerangers/superfile.git /opt/superfile
cd /opt/superfile/proxmox
./full-install.sh

### What Gets Installed

The installer will:
1. ✅ Auto-detect your OS, architecture, and shell
2. ✅ Install dependencies (neovim, zoxide, nerd fonts, exiftool)
3. ✅ Build Superfile from source
4. ✅ Install Proxmox helper scripts
5. ✅ Configure your shell environment
6. ✅ Set up optimized defaults

---

## 📖 Usage

### Launch Superfile
spf # Launch in current directory
spf /etc/pve # Launch in specific directory
spf /var/log # Browse logs

### Proxmox Tools

Access from within Superfile using `:` command mode:

:pve-status # Infrastructure dashboard
:mount-status # Filesystem monitor
:vm-list # VM overview


Or from terminal:

pve-status # Direct access
spf-help # View full help
spf-cheatsheet # Quick reference
verify-superfile # Run verification suite


### Vim Hotkeys

| Key | Action |
|---|---|
| `j` / `k` | Navigate down/up |
| `h` / `l` | Parent dir / Enter dir |
| `y` / `x` / `p` | Copy / Cut / Paste |
| `a` | Create new file/folder |
| `r` | Rename |
| `d` | Delete |
| `?` | Toggle help |

---

## 🔧 Configuration

Configuration files are located in `~/.config/superfile/`:

~/.config/superfile/
├── config.toml # Main configuration
├── hotkeys.toml # Custom hotkeys
└── theme/ # 21 available themes
└── catppuccin.toml


### Change Theme

Edit `~/.config/superfile/config.toml`:

theme = 'catppuccin' # default

theme = 'dracula'
theme = 'nord'
theme = 'tokyonight'

---

## 📊 Verification

Run comprehensive test suite:

verify-superfile

**Expected result**: 71/81 tests passing (87.7% success)

---

## 🏗️ Infrastructure

**Deployed on**:
- Digital Dakwah Proxmox Server
- Nextcloud LXC (CT 202)
- Debian 12 (bookworm)
- Network: 192.168.1.202

**Organization**: [iampowerangers](https://github.com/iampowerangers)  
**Maintained by**: Digital Dakwah Infrastructure Team

---

## 🔄 Updates

### Pull Upstream Updates

cd /opt/superfile

Add upstream if not added
git remote add upstream https://github.com/yorukot/superfile.git

Fetch and merge
git fetch upstream
git merge upstream/main

Rebuild
./build.sh
sudo cp bin/spf /usr/local/bin/


---

## 📝 Changelog

### v1.0.0 - Digital Dakwah Edition (2025-11-10)

**Added**:
- Proxmox integration with 7 helper scripts
- Custom Digital Dakwah help system
- Pre-configured Catppuccin theme
- Vim hotkeys as default
- Automated installation script
- Comprehensive verification suite

**Modified**:
- Embedded config defaults (theme, hotkeys, bat)
- Auto-update disabled for stability
- Optimized for LXC deployment

**Optimized**:
- Removed build artifacts (saved 861MB)
- Cleaned Go cache
- Minimal footprint: ~135MB

---

## 🤝 Contributing

This is a customized fork for Digital Dakwah infrastructure. 

**For core Superfile contributions**: [yorukot/superfile](https://github.com/yorukot/superfile)

**For Digital Dakwah improvements**:
1. Fork this repository
2. Create feature branch: `git checkout -b feature/my-feature`
3. Commit changes: `git commit -am 'Add feature'`
4. Push: `git push origin feature/my-feature`
5. Submit Pull Request to `digitaldakwah` branch

---

## 📄 License

MIT License - see [LICENSE](LICENSE) file

Based on [yorukot/superfile](https://github.com/yorukot/superfile) by @yorukot

---

## 🙏 Acknowledgments

- **@yorukot** - Original Superfile creator
- **@lazysegtree** - Core Superfile maintainer
- **Digital Dakwah Team** - Proxmox integration and customizations

---

## 📬 Support

- **Issues**: [GitHub Issues](https://github.com/iampowerangers/superfile/issues)
- **Organization**: [iampowerangers](https://github.com/iampowerangers)
- **Upstream Docs**: [superfile.dev](https://superfile.dev)

---

**Built with ❤️ for Digital Dakwah Infrastructure**
README


