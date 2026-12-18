#!/usr/bin/env bash
# IP Hunter - authorized network security assessment helper
# Performs discovery and service-version identification only. No exploitation.

set -Eeuo pipefail

APP_NAME="IP Hunter"
VERSION="1.0.0"
REPORT_DIR="${IP_HUNTER_REPORT_DIR:-reports}"

green=$'\033[0;32m'
cyan=$'\033[0;36m'
yellow=$'\033[1;33m'
red=$'\033[0;31m'
reset=$'\033[0m'

banner() {
  printf '%s\n' "${cyan}"
  printf '  _____ _____    _   _ _   _ _   _ _____ _____ ____  \n'
  printf ' |_   _|  __ \\  | | | | | | | \\ | |_   _| ____|  _ \\ \n'
  printf '   | | | |__) | | |_| | | | |  \\| | | | |  _| | |_) |\n'
  printf '   | | |  ___/  |  _  | |_| | |\\  | | | | |___|  _ < \n'
  printf '   |_| |_|      |_| |_|\\___/|_| \\_| |_| |_____|_| \\_\\\n'
  printf '%s\n' "${reset}"
  printf '%s v%s — authorized defensive scanner only\n\n' "$APP_NAME" "$VERSION"
}

usage() {
  cat <<'EOF'
Usage:
  ./ip-hunter.sh

The interactive scanner asks for:
  - A single IP address or hostname you own or are authorized to assess.
  - Confirmation that you have permission.

Scan profile:
  - TCP top 1000 ports
  - Service/version identification
  - No exploit scripts, brute force, stealth, or denial-of-service tests
  - Text and Nmap XML reports saved under reports/

Environment:
  IP_HUNTER_REPORT_DIR=path   Change report output directory
EOF
}

fail() {
  printf '%s[!] %s%s\n' "$red" "$*" "$reset" >&2
  exit 1
}

check_dependencies() {
  command -v nmap >/dev/null 2>&1 || fail "Nmap is not installed. Install it with your Linux package manager."
  command -v timeout >/dev/null 2>&1 || fail "The 'timeout' command is required."
}

validate_target() {
  local target="$1"
  [[ -n "$target" ]] || return 1
  # Permit IPv4, IPv6, and DNS hostnames; reject Nmap target-list syntax and options.
  [[ "$target" != -* ]] || return 1
  [[ "$target" != *","* && "$target" != *"/"* && "$target" != *" "* ]] || return 1
  [[ "$target" =~ ^[A-Za-z0-9:.%-]+$ ]] || return 1
  return 0
}

main() {
  banner
  if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
  fi
  [[ $# -eq 0 ]] || fail "This tool accepts no command-line target. Run it interactively."

  check_dependencies

  printf '%sIMPORTANT:%s Use this tool only on systems you own or have explicit permission to test.\n' "$yellow" "$reset"
  printf 'It performs a limited TCP/service scan and does not exploit vulnerabilities.\n\n'

  local target confirmation
  read -r -p "Target IP address or hostname: " target
  validate_target "$target" || fail "Invalid target format. Enter one IP address or hostname only."

  read -r -p "Type AUTHORIZED to confirm you have permission: " confirmation
  [[ "$confirmation" == "AUTHORIZED" ]] || fail "Permission not confirmed. Scan cancelled."

  mkdir -p "$REPORT_DIR"
  local stamp safe_target base
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  safe_target="$(printf '%s' "$target" | tr -c 'A-Za-z0-9._-' '_')"
  base="${REPORT_DIR%/}/ip-hunter_${safe_target}_${stamp}"

  printf '\n%s[*] Starting authorized scan of %s%s\n' "$cyan" "$target" "$reset"
  printf '[*] Profile: TCP top 1000 ports + service/version detection\n'
  printf '[*] Reports: %s.txt and %s.xml\n\n' "$base" "$base"

  {
    printf 'IP Hunter report\n'
    printf 'Target: %s\n' "$target"
    printf 'UTC time: %s\n' "$stamp"
    printf 'Profile: TCP top 1000 ports + service/version detection\n'
    printf 'Scope: Run only with explicit authorization.\n\n'
  } > "${base}.txt"

  # -Pn avoids host-discovery false negatives; --top-ports limits scan scope.
  # -sV identifies service versions. No NSE vulnerability/exploit scripts are used.
  if ! timeout 15m nmap -n -Pn -sT -sV --version-light --top-ports 1000 \
      --reason --open -T3 -oN "${base}.txt" -oX "${base}.xml" "$target"; then
    printf '\n%s[!] Scan did not complete successfully. Check connectivity and permissions.%s\n' "$yellow" "$reset"
    exit 2
  fi

  printf '\n%s[+] Scan complete.%s\n' "$green" "$reset"
  printf 'Text report: %s.txt\nXML report:  %s.xml\n' "$base" "$base"
  printf '\nReview exposed services and verify whether each is expected. An open port is not proof of a vulnerability.\n'
}

main "$@"
