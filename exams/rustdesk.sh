#!/bin/bash
set -e

#######################################
# Variables (EDIT THESE)
#######################################
VERSION="1.4.5"
HOST="rustdesk.synnefo.lab"
KEY="qAKWWeBDuF6yJSLhNeCtass2WtU79P9XN5651F+Y00U="

#######################################
# Internal variables
#######################################
ARCH="x86_64"
PACKAGE_NAME="rustdesk-${VERSION}-${ARCH}.deb"
DOWNLOAD_URL="https://github.com/rustdesk/rustdesk/releases/download/${VERSION}/${PACKAGE_NAME}"
TMP_PATH="/tmp/${PACKAGE_NAME}"

#######################################
# Ensure running as root
#######################################
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (use sudo)."
  exit 1
fi

echo "==================================="
echo "RustDesk Installer / Upgrader"
echo "Target Version: ${VERSION}"
echo "==================================="

#######################################
# Check for existing installation
#######################################
if dpkg -l | grep -q "^ii  rustdesk "; then
    CURRENT_VERSION=$(dpkg -s rustdesk | grep Version | awk '{print $2}')
    echo "Existing RustDesk version detected: ${CURRENT_VERSION}"
    echo "Removing previous version..."

    systemctl stop rustdesk 2>/dev/null || true
    dpkg --force-all --purge rustdesk
fi

#######################################
# Download new version
#######################################
echo "Downloading RustDesk ${VERSION}..."
curl -L -o "${TMP_PATH}" "${DOWNLOAD_URL}"

#######################################
# Install new version
#######################################
echo "Installing RustDesk ${VERSION}..."
apt install -y "${TMP_PATH}"

#######################################
# Ensure service is enabled and running
#######################################
systemctl enable rustdesk
systemctl start rustdesk
echo "waiting for the service to start"
sleep 3

#######################################
# Apply configuration (requires running service)
#######################################
echo "Applying configuration..."
rustdesk --config "host=${HOST},key=${KEY}"

#######################################
# Restart service to reload config
#######################################
systemctl restart rustdesk

#######################################
# Cleanup installer
#######################################
rm -f "${TMP_PATH}"

echo "==================================="
echo "RustDesk ${VERSION} installed successfully!"
echo "Host configured: ${HOST}"
echo "==================================="
