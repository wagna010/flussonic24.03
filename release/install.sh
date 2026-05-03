#!/usr/bin/env bash
set -euo pipefail

# Flussonic 24.03 one-shot installer for Ubuntu 22.04 / 24.04
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/<USER>/<REPO>/main/install.sh | sudo bash
#
# Override the download base (e.g. for a fork) by exporting:
#   FLUSSONIC_RELEASE_URL=https://github.com/<USER>/<REPO>/releases/download/<TAG>

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

REPO_OWNER="${REPO_OWNER:-CHANGE_ME_OWNER}"
REPO_NAME="${REPO_NAME:-CHANGE_ME_REPO}"
RELEASE_TAG="${RELEASE_TAG:-v24.03}"
RELEASE_URL="${FLUSSONIC_RELEASE_URL:-https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/download/${RELEASE_TAG}}"
RAW_URL="${FLUSSONIC_RAW_URL:-https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/main}"

WORKDIR="$(mktemp -d -t flussonic-install-XXXXXX)"
trap 'rm -rf "$WORKDIR"' EXIT

DEB_FILES=(
  "flussonic-erlang_26.1.2.3_all.deb"
  "flussonic_24.03_all.deb"
  "flussonic-python_23.08.10_all.deb"
  "flussonic-transcoder_23.02.0_all.deb"
  "flussonic-transcoder-base_23.02.0_all.deb"
  "flussonic-qsv_23.02.7_all.deb"
)

log()  { echo -e "${GREEN}[+]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[x]${NC} $*" >&2; }

require_root() {
  if [[ $EUID -ne 0 ]]; then
    err "This installer must run as root. Try: curl -fsSL <url> | sudo bash"
    exit 1
  fi
}

install_prereqs() {
  log "Updating apt and installing prerequisites"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -y
  apt-get install -y --no-install-recommends curl wget ca-certificates unzip
}

download_packages() {
  log "Downloading Flussonic packages from ${RELEASE_URL}"
  cd "$WORKDIR"
  for f in "${DEB_FILES[@]}"; do
    log "  -> ${f}"
    if ! curl -fL --retry 3 --retry-delay 2 -o "${f}" "${RELEASE_URL}/${f}"; then
      err "Failed to download ${f} from ${RELEASE_URL}"
      exit 1
    fi
  done
}

install_packages() {
  log "Installing .deb packages"
  cd "$WORKDIR"
  apt-get install -y ./flussonic-erlang_26.1.2.3_all.deb || dpkg -i flussonic-erlang_26.1.2.3_all.deb || true
  dpkg -i ./*.deb || true
  log "Fixing dependencies"
  apt-get install -f -y
}

install_config() {
  log "Installing flussonic.conf"
  mkdir -p /etc/flussonic
  if ! curl -fsSL -o /etc/flussonic/flussonic.conf "${RAW_URL}/flussonic.conf"; then
    warn "Could not fetch flussonic.conf from ${RAW_URL}; writing default"
    cat > /etc/flussonic/flussonic.conf <<'EOF'
http 80;
rtmp 1935;
pulsedb /var/lib/flussonic;
session_log /var/lib/flussonic;
edit_auth admin admin123;
EOF
  fi
}

patch_hosts() {
  log "Patching /etc/hosts (license redirect)"
  local marker="# Flussonic Crack"
  local line="127.0.0.1 license4.erlyvideo.org license4-1.erlyvideo.org license4-2.erlyvideo.org license4.flussonic.com debian.erlyvideo.org apt.flussonic.com pulse.erlyvideo.org erlyvideo.ru erlyvideo.org"
  if ! grep -qF "$marker" /etc/hosts; then
    {
      echo ""
      echo "$marker"
      echo "$line"
    } >> /etc/hosts
  else
    warn "/etc/hosts already patched, skipping"
  fi
}

restart_service() {
  log "Restarting flussonic service"
  systemctl daemon-reload || true
  systemctl restart flussonic || service flussonic restart || true
}

print_summary() {
  local ip
  ip="$(curl -fsS --max-time 5 ifconfig.me || echo "<server-ip>")"
  echo
  echo -e "${GREEN}===========================================${NC}"
  echo -e "${GREEN} Flussonic 24.03 installed successfully${NC}"
  echo -e "${GREEN}===========================================${NC}"
  echo "URL:      http://${ip}:80"
  echo "Username: admin"
  echo "Password: admin123"
  echo
  echo "License (paste in UI if asked):"
  echo "  l4|AbOFvyPq7piW0ub_MfFUL2|r6BzpmVPpjgKpn9IunpFp6lLbCZOp3"
  echo
}

main() {
  require_root
  install_prereqs
  download_packages
  install_packages
  install_config
  patch_hosts
  restart_service
  print_summary
}

main "$@"
