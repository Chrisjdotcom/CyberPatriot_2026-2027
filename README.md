# Debian-12-Script
Basic script for Debian 12 CyberPatriot competition. This will run through basic commands through terminal.
how to run:
sudo apt install -y git
git clone https://github.com/Chrisjdotcom/Debian-12-Script.git
cd cp-debian12
chmod +x Script.sh
sudo ./Script.sh
Run these commands one by one

| OS | CyberPatriot 19 (2026-27) rounds | Checklist |
|---|---|---|
| Windows 11 / 10 | Round 1, Round 2 | [docs/checklists/windows-10-11.md](docs/checklists/windows-10-11.md) |
| Windows Server 2022 / 2019 / 2016 | Round 2, State, Semifinals | [docs/checklists/windows-server.md](docs/checklists/windows-server.md) |
| Linux Mint 21 | Round 1, State, Semifinals | [docs/checklists/linux-mint.md](docs/checklists/linux-mint.md) |
| Debian 12 | Round 2, State, Semifinals | [docs/checklists/debian.md](docs/checklists/debian.md) |

### Scripts
| Script | Works on |
|---|---|
| [`scripts/linux/harden.sh`](scripts/linux/harden.sh) | Linux Mint 20–22, Debian 11–12, Ubuntu 20.04–24.04 |
| [`scripts/windows/Harden.ps1`](scripts/windows/Harden.ps1) | Windows 10/11, Windows Server 2016–2022 (Domain Controller aware) |
| [`scripts/freebsd/harden.sh`](scripts/freebsd/harden.sh) | FreeBSD 13–14 |
