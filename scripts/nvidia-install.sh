#!/usr/bin/env bash
# Install the recommended NVIDIA driver. Called by bootstrap.sh as the normal user; uses sudo where root is needed.
set -Eeuo pipefail

# lspci (pciutils) to detect the GPU, ubuntu-drivers to pick the right driver
sudo apt-get install -y pciutils ubuntu-drivers-common

if ! lspci | grep -qi nvidia; then
    echo "No NVIDIA GPU found (e.g. docker or VM), skipping."
    exit 0
fi

# Show what Ubuntu detects and recommends
ubuntu-drivers devices || true

# Install the recommended driver (same as "Additional Drivers" in the GUI)
sudo ubuntu-drivers install

echo "NVIDIA driver installed: reboot to load it, then check with 'nvidia-smi'."
echo "With Secure Boot on, you may be asked at reboot to enroll a MOK key (blue screen)."
