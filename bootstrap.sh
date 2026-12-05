#!/usr/bin/env bash
# Exit on error, undefined variables, and failed pipes
set -Eeuo pipefail
trap 'echo; echo "ERROR: bootstrap failed at line $LINENO"; read -rp "Press Enter to close..."' ERR

# --------------------------------------------------
# Configuration
# --------------------------------------------------
SCRIPT_NAME="$(basename "$0")"

SELECTION=false
INSTALL_ALL=false

INSTALL_ESSENTIALS=false
INSTALL_PYENV=false
INSTALL_YQ=false
INSTALL_GITLFS=false
INSTALL_GLAB=false
INSTALL_DOCKER_ENGINE=false
INSTALL_CHROME=false
INSTALL_SUBLIME=false
INSTALL_VSCODE=false
INSTALL_GNOME=false
INSTALL_AUDIO=false
INSTALL_VLC=false
INSTALL_SPICETIFY=false
INSTALL_TEAMS=false
INSTALL_CLAUDE_CODE=false
INSTALL_OBSIDIAN=false
INSTALL_CARGO=false
INSTALL_TLDR=false

YELLOW='\e[33m'
TXT_COLOR_RESET='\e[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# --------------------------------------------------
# Help
# --------------------------------------------------

usage() {
    cat <<EOF
Usage:
  $SCRIPT_NAME --all
  $SCRIPT_NAME --selection [OPTIONS]

Main options:
  --all                 Install everything
  --selection           Enable selective installation

Selection options (require --selection):
  --essentials          Install git, curl, wget, gpg and tmux
  --pyenv               Install pyenv and build dependencies
  --yq                  Install yq
  --git-lfs             Install git-lfs
  --glab                Install gitlab cli
  --docker_engine       Install Docker Engine
  --chrome              Install Google Chrome
  --sublime             Install Sublime Text
  --vscode              Install Visual Studio Code
  --gnome-extensions    Install GNOME Browser Connector
  --audio               Install PulseAudio Volume Control
  --vlc                 Install VLC
  --spicetify           Install Spicetify
  --teams               Install Teams for Linux
  --claude_code         Install Claude Code
  --obsidian            Install Obsidian
  --cargo               Install Cargo (RUST)
  --tldr                Install tldr (tealdeer), requires --cargo

Other options:
  -h, --help            Display this help

Examples:
  $SCRIPT_NAME --all
  $SCRIPT_NAME --selection --essentials
  $SCRIPT_NAME --selection --chrome --sublime
  $SCRIPT_NAME --selection --docker --chrome --vscode
  $SCRIPT_NAME --selection --essentials --audio --vlc

EOF
}

# --------------------------------------------------
# Argument parsing
# --------------------------------------------------

if [[ $# -eq 0 ]]; then
    usage
    exit 0
fi

for arg in "$@"; do
    case "$arg" in
        --all)
            INSTALL_ALL=true
            ;;
        --selection)
            SELECTION=true
            ;;
        --essentials)
            INSTALL_ESSENTIALS=true
            ;;
        --pyenv)
            INSTALL_PYENV=true
            ;;
        --yq)
            INSTALL_YQ=true
            ;;
        --git-lfs)
            INSTALL_GITLFS=true
            ;;
        --glab)
            INSTALL_GLAB=true
            ;;
        --docker_engine)
            INSTALL_DOCKER_ENGINE=true
            ;;
        --chrome)
            INSTALL_CHROME=true
            ;;
        --sublime)
            INSTALL_SUBLIME=true
            ;;
        --vscode)
            INSTALL_VSCODE=true
            ;;
        --gnome-extensions)
            INSTALL_GNOME=true
            ;;
        --audio)
            INSTALL_AUDIO=true
            ;;
        --vlc)
            INSTALL_VLC=true
            ;;
        --spicetify)
            INSTALL_SPICETIFY=true
            ;;
        --teams)
            INSTALL_TEAMS=true
            ;;
        --claude_code)
            INSTALL_CLAUDE_CODE=true
            ;;
        --obsidian)
            INSTALL_OBSIDIAN=true
            ;;
        --cargo)
            INSTALL_CARGO=true
            ;;
        --tldr)
            INSTALL_TLDR=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "ERROR: Unknown option: $arg"
            usage
            exit 1
            ;;
    esac
done

# --------------------------------------------------
# Validate arguments
# --------------------------------------------------

if [[ "$INSTALL_ALL" == true && "$SELECTION" == true ]]; then
    echo "ERROR: --all and --selection cannot be used together."
    exit 1
fi

if [[ "$INSTALL_ALL" == true ]]; then
    INSTALL_ESSENTIALS=true
    INSTALL_YQ=true
    INSTALL_PYENV=true
    INSTALL_GITLFS=true
    INSTALL_GLAB=true
    INSTALL_DOCKER_ENGINE=true
    INSTALL_CHROME=true
    INSTALL_SUBLIME=true
    INSTALL_VSCODE=true
    INSTALL_GNOME=true
    INSTALL_AUDIO=true
    INSTALL_VLC=true
    INSTALL_SPICETIFY=true
    INSTALL_TEAMS=true
    INSTALL_CLAUDE_CODE=true
    INSTALL_OBSIDIAN=true
    INSTALL_CARGO=true
    INSTALL_TLDR=true
fi

if [[ "$SELECTION" == false && "$INSTALL_ALL" == false ]]; then
    echo "ERROR: You must specify --all or --selection."
    usage
    exit 1
fi

if [[ "$SELECTION" == true ]] &&
   [[ "$INSTALL_ESSENTIALS" == false &&
      "$INSTALL_YQ" == false &&
      "$INSTALL_PYENV" == false &&
      "$INSTALL_GITLFS" == false &&
      "$INSTALL_GLAB" == false &&
      "$INSTALL_DOCKER_ENGINE" == false &&
      "$INSTALL_CHROME" == false &&
      "$INSTALL_SUBLIME" == false &&
      "$INSTALL_VSCODE" == false &&
      "$INSTALL_GNOME" == false &&
      "$INSTALL_AUDIO" == false &&
      "$INSTALL_SPICETIFY" == false &&
      "$INSTALL_VLC" == false &&
      "$INSTALL_TEAMS" == false &&
      "$INSTALL_CLAUDE_CODE" == false &&
      "$INSTALL_OBSIDIAN" == false &&
      "$INSTALL_CARGO" == false &&
      "$INSTALL_TLDR" == false ]]; then
    echo "ERROR: Select at least one component."
    usage
    exit 1
fi

if [[ "$INSTALL_TLDR" == true && "$INSTALL_CARGO" == false ]]; then
    echo "ERROR: --tldr requires --cargo to be selected too."
    usage
    exit 1
fi

# --------------------------------------------------
# Helper
# --------------------------------------------------
info() { echo -e "\n${YELLOW}$*${TXT_COLOR_RESET}"; }

# Run one of the per-program install scripts in scripts/
run_script() {
    local script="$SCRIPT_DIR/scripts/$1"
    if [[ ! -f "$script" ]]; then
        echo "ERROR: $script not found!"
        exit 1
    fi
    bash "$script"
}
 
# Privileges: run as the normal user, elevate per command
# (same as typing "sudo apt install ..." in a terminal)
if [[ $EUID -eq 0 ]]; then
    echo "ERROR: Run this script as your normal user, without sudo."
    echo "       It calls sudo itself where root is needed, so per-user tools"
    echo "       (pyenv, claude code, ...) install into your home, not /root."
    exit 1
fi

info "Some steps need root, sudo may ask for your password once..."
sudo -v
# Keep the sudo timestamp fresh until this script exits, so a long run
# doesn't prompt again halfway through.
while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
# --------------------------------------------------
# Installation functions
# --------------------------------------------------

info "Updating system packages..."
sudo apt-get update
sudo apt-get upgrade -y

install_essentials() {
    info "Installing essentials..."
    sudo apt-get install -y git curl wget gpg tmux
}

install_pyenv() {
    info "Installing pyenv"
    run_script pyenv-install.sh
}

# not tested yet
install_yq(){
    info "Installing yq..."
    sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/local/bin/yq &&\
    sudo chmod +x /usr/local/bin/yq
}

# not tested yet
install_gitlfs(){
    info "Installing git-lfs..."
    curl -s https://packagecloud.io/install/repositories/github/git-lfs/script.deb.sh | sudo bash
}

# not tested yet
install_glab() {
    info "Installing gitlab..."
    sudo apt install -y glab
}

install_chrome() {
    info "Installing Google Chrome..."
    run_script chrome-install.sh
}

install_gnome_extensions(){
    info "Installing gnome-browser-connector..."
    sudo apt install gnome-browser-connector
}

install_sublime() {
    info "Installing sublime text..."
    run_script sublime-install.sh
}

install_vscode() {
    info "Installing vscode..."
    run_script vscode-install.sh
}

install_audio(){
    info "Installing PulseAudio Volume Control..."
    sudo apt install -y pavucontrol
}

install_vlc() {
    info "Installing VLC..."
    sudo apt-get install -y vlc
}

install_docker_engine() {
    info "Installing docker engine..."
    run_script docker-install.sh
}

install_spicetify(){
    info "Installing spotify and spicetify..."
    echo "Warning: Nothing has been done here, run the script for spotify manually afterwards"
    # run_script spicetify-install.sh
}

install_teams(){
    info "Installing teams-for-linux..."
    sudo snap install teams-for-linux
}

install_claude_code(){
    info "Installing claude-code..."
    curl -fsSL https://claude.ai/install.sh | bash
}

#install_claude_desktop(){
    # Download signing key and verify with gpg
    # apt install curl gnupg
    # curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc
    # echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | tee /etc/apt/sources.list.d/claude-desktop.list
    # sudo apt update && sudo apt install claude-desktop
#}

install_obsidian() {
    info "Installing Obsidian..."
    run_script obsidian-install.sh
}

install_cargo(){
    sudo curl https://sh.rustup.rs -sSf |  sh -s -- -y
}

install_tldr(){
    info "Installing Teal Deer"
    # tldr is not active until you reload bash
    cargo install tealdeer
    # shellcheck source=/dev/null
    source ~/.bashrc
    tldr --update
    # tldr autocomplete
    curl -L -o bash_tealdeer https://raw.githubusercontent.com/tealdeer-rs/tealdeer/main/completion/bash_tealdeer
    sudo cp ./bash_tealdeer /usr/share/bash-completion/completions/tldr
}

# --------------------------------------------------
# Update
# --------------------------------------------------
info "UPDATING UBUNTU"
sudo apt update -y && sudo apt upgrade -y

# --------------------------------------------------
# Execute selected installations
# --------------------------------------------------

[[ "$INSTALL_ESSENTIALS" == true ]] && install_essentials
[[ "$INSTALL_YQ" == true ]] && install_yq
[[ "$INSTALL_PYENV" == true ]] && install_pyenv
[[ "$INSTALL_GITLFS" == true ]] && install_gitlfs
[[ "$INSTALL_GLAB" == true ]] && install_glab
[[ "$INSTALL_CHROME" == true ]] && install_chrome
[[ "$INSTALL_GNOME" == true ]] && install_gnome_extensions
[[ "$INSTALL_SUBLIME" == true ]] && install_sublime
[[ "$INSTALL_VSCODE" == true ]] && install_vscode
[[ "$INSTALL_AUDIO" == true ]] && install_audio
[[ "$INSTALL_VLC" == true ]] && install_vlc
[[ "$INSTALL_DOCKER_ENGINE" == true ]] && install_docker_engine
[[ "$INSTALL_SPICETIFY" == true ]] && install_spicetify
[[ "$INSTALL_TEAMS" == true ]] && install_teams
[[ "$INSTALL_CLAUDE_CODE" == true ]] && install_claude_code
[[ "$INSTALL_OBSIDIAN" == true ]] && install_obsidian
[[ "$INSTALL_CARGO" == true ]] && install_cargo
[[ "$INSTALL_TLDR" == true ]] && install_tldr

# --------------------------------------------------
# Remove obsolete packages
# --------------------------------------------------
sudo apt autoremove -y

# --------------------------------------------------
# Finished
# --------------------------------------------------

echo
echo "========================================"
echo " Ubuntu setup completed successfully!"
echo " You may need to clean up ~/Downloads folder, or the folder in which you ran this script"
echo "========================================"
