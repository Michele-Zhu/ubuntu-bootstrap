#!/usr/bin/env bash
# Exit if it fails
set -Eeuo pipefail

# Folder this script lives in, so it works from any current directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Setting up templates"

mkdir -p ~/Templates

# Copy every file in templates/ (to add a template, just drop a file in there)
cp -r "$SCRIPT_DIR/templates/." ~/Templates/

echo "Done!"
