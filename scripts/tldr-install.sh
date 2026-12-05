#!/usr/bin/env bash
# Install tldr (tealdeer) with cargo. Called by bootstrap.sh as the normal user; uses sudo where root is needed.
set -Eeuo pipefail

# Put cargo (and the tldr it installs) on PATH for this script.
# rustup only adds this to your shell config, which a script doesn't read.
# shellcheck source=/dev/null
source "$HOME/.cargo/env"

cargo install tealdeer
tldr --update

# Bash autocomplete for tldr
curl -fsSL https://raw.githubusercontent.com/tealdeer-rs/tealdeer/main/completion/bash_tealdeer \
    | sudo tee /usr/share/bash-completion/completions/tldr > /dev/null

echo "tldr installed: open a new terminal to use it."
