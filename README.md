# IP Hunter

**IP Hunter** is a Bash-based helper for basic, authorized network security assessment on Linux. It runs a bounded Nmap TCP scan and records service/version information.

> **Permission required:** Only scan devices and networks you own or have explicit permission to assess. Do not use this project to access, disrupt, or test other people's systems.

## Features

- Interactive terminal interface
- Single IP address or hostname per scan
- Explicit authorization confirmation before scanning
- TCP scan of the 1,000 most common ports
- Lightweight service/version identification
- Saves human-readable `.txt` and Nmap `.xml` reports
- 15-minute execution timeout

## What it does not do

IP Hunter does not exploit vulnerabilities, attempt logins, brute-force credentials, evade monitoring, or run intrusive vulnerability scripts. An open port or detected service version does not by itself prove that a system is vulnerable.

## Requirements

- Linux
- Bash 4+
- Nmap
- `timeout` (usually provided by GNU coreutils)

### Install Nmap

Debian / Kali Linux:

```bash
sudo apt update
sudo apt install nmap
```

Arch Linux:

```bash
sudo pacman -S nmap
```

## Run

```bash
git clone https://github.com/YOUR-USERNAME/IP-HUNTER.git
cd IP-HUNTER
chmod +x ip-hunter.sh
./ip-hunter.sh
```

Enter one authorized target and type `AUTHORIZED` when prompted.

## Reports

Reports are saved in `reports/` by default:

- `*.txt` — readable scan output
- `*.xml` — Nmap XML output for later review

To choose another report directory:

```bash
IP_HUNTER_REPORT_DIR="$HOME/ip-hunter-reports" ./ip-hunter.sh
```

## Upload to GitHub

Create an empty repository named `IP-HUNTER` on GitHub, then run:

```bash
git init
git add .
git commit -m "Initial release: IP Hunter"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/IP-HUNTER.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username.

## Responsible use

You are responsible for obtaining permission and complying with applicable laws, network policies, and organizational rules. Keep scans within the approved scope and rate limits. Do not publish reports containing private or sensitive network details.
