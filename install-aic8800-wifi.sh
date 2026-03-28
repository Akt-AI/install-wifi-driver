#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$SCRIPT_DIR/downloads"
RELEASE_API_URL="https://api.github.com/repos/radxa-pkg/aic8800/releases/latest"

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

extract_url() {
  local pattern="$1"
  grep -oE "\"browser_download_url\": \"[^\"]*${pattern}[^\"]*\"" |
    sed -E 's/^"browser_download_url": "([^"]+)"$/\1/' |
    head -n1
}

download_file() {
  local url="$1"
  local output="$2"
  echo "Downloading $(basename "$output")"
  curl -fL --retry 3 --retry-delay 2 -o "$output" "$url"
}

require_cmd apt-get
require_cmd curl
require_cmd grep
require_cmd sed
require_cmd modprobe
require_cmd depmod
require_cmd uname

echo "[1/6] Installing build prerequisites"
apt-get update
apt-get install -y dkms build-essential "linux-headers-$(uname -r)" network-manager iw

echo "[2/6] Querying latest AIC8800 release"
release_json="$(curl -fsSL "$RELEASE_API_URL")"

firmware_url="$(printf '%s\n' "$release_json" | extract_url 'aic8800-firmware_.*_all\.deb')"
driver_url="$(printf '%s\n' "$release_json" | extract_url 'aic8800-usb-dkms_.*_all\.deb')"

if [[ -z "$firmware_url" || -z "$driver_url" ]]; then
  echo "Could not locate required release assets in $RELEASE_API_URL" >&2
  exit 1
fi

firmware_pkg="$(basename "$firmware_url")"
driver_pkg="$(basename "$driver_url")"

echo "[3/6] Downloading driver packages"
download_file "$firmware_url" "$firmware_pkg"
download_file "$driver_url" "$driver_pkg"

echo "[4/6] Installing AIC8800 firmware and DKMS driver"
apt-get install -y "./$firmware_pkg" "./$driver_pkg"

echo "[5/6] Refreshing module dependency map and loading Wi-Fi modules"
depmod -a
modprobe aic_load_fw_usb || true
modprobe aic8800_fdrv_usb

echo "[6/6] Current Wi-Fi devices"
nmcli device status || true
iw dev || true
lsmod | grep -i aic || true

echo
echo "If Wi-Fi still does not appear, unplug and replug the USB adapter or reboot once."
