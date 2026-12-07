#!/usr/bin/env bash
# Exit on error, undefined variables, and failed pipes
set -Eeuo pipefail
trap 'echo; echo "ERROR: bootstrap failed at line $LINENO"; read -rp "Press Enter to close..."' ERR

# --------------------------------------------------
# Configuration
# --------------------------------------------------
SELECTION=false
INSTALL_ALL=false
INSTALL_MINIMAL=false

# Components installed by --minimal (flags from the table below; install order still follows the table)
MINIMAL=(essentials uv glab git-lfs vscode docker_engine teams claude_code)

# Components: one line each, "flag | install function | description".
# The order of this list is the install order.
# To add a tool: add a line here and write its install_* function below.
COMPONENTS=(
    "essentials       | install_essentials       | Install git, curl, wget, gpg and tmux"
    "nvidia           | install_nvidia           | Install recommended NVIDIA drivers (needs reboot)"
    "yq               | install_yq               | Install yq"
    "pyenv            | install_pyenv            | Install pyenv and build dependencies"
    "uv               | install_uv               | Install uv (Python package manager)"
    "git-lfs          | install_gitlfs           | Install git-lfs"
    "glab             | install_glab             | Install gitlab cli"
    "chrome           | install_chrome           | Install Google Chrome"
    "gnome-extensions | install_gnome_extensions | Install GNOME Browser Connector"
    "sublime          | install_sublime          | Install Sublime Text"
    "vscode           | install_vscode           | Install Visual Studio Code"
    "audio            | install_audio            | Install PulseAudio Volume Control"
    "vlc              | install_vlc              | Install VLC"
    "docker_engine    | install_docker_engine    | Install Docker Engine"
    "spicetify        | install_spicetify        | Install Spicetify"
    "teams            | install_teams            | Install Teams for Linux"
    "claude_code      | install_claude_code      | Install Claude Code"
    "obsidian         | install_obsidian         | Install Obsidian"
    "cargo            | install_cargo            | Install Cargo (RUST)"
    "tldr             | install_tldr             | Install tldr (tealdeer), requires cargo"
)

# Split the table: ORDER = flags in install order, FUNC/DESC = lookup by flag
ORDER=()
declare -A FUNC=() DESC=() SELECTED=()
for line in "${COMPONENTS[@]}"; do
    IFS='|' read -r flag func desc <<< "$line"
    read -r flag <<< "$flag"; read -r func <<< "$func"; read -r desc <<< "$desc"  # trim spaces
    ORDER+=("$flag")
    FUNC[$flag]="$func"
    DESC[$flag]="$desc"
done

YELLOW='\e[33m'
TXT_COLOR_RESET='\e[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="$(basename "$0")"

# Work from ~/Downloads, or ~ when it doesn't exist (e.g. docker).
# Must stay below SCRIPT_DIR: that line resolves a relative path from the current dir.
if [[ -d "$HOME/Downloads" ]]; then
    cd "$HOME/Downloads"
else
    cd "$HOME"
fi
# --------------------------------------------------
# Help
# --------------------------------------------------

usage() {
    cat <<EOF
Usage:
  $SCRIPT_NAME -a|--all
  $SCRIPT_NAME -m|--minimal
  $SCRIPT_NAME -s|--selection PACKAGE...

Main options (pick one):
  -a, --all             Install everything
  -m, --minimal         Install only: ${MINIMAL[*]}
  -s, --selection       Install only the packages listed after it

Packages (names without --, require -s|--selection):
EOF
    for flag in "${ORDER[@]}"; do
        printf "  %-21s %s\n" "$flag" "${DESC[$flag]}"
    done
    cat <<EOF

Other options:
  -h, --help            Display this help

Examples:
  $SCRIPT_NAME -a
  $SCRIPT_NAME -m
  $SCRIPT_NAME -s essentials
  $SCRIPT_NAME -s chrome sublime
  $SCRIPT_NAME --selection docker_engine chrome vscode
  $SCRIPT_NAME -s cargo tldr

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
        -a|--all)
            INSTALL_ALL=true
            ;;
        -m|--minimal)
            INSTALL_MINIMAL=true
            ;;
        -s|--selection)
            SELECTION=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            flag="$arg"
            if [[ -z "${FUNC[$flag]:-}" ]]; then
                echo "ERROR: Unknown option: $arg"
                usage
                exit 1
            fi
            SELECTED[$flag]=1
            ;;
    esac
done

# --------------------------------------------------
# Validate arguments
# --------------------------------------------------

modes=0
for mode in "$INSTALL_ALL" "$INSTALL_MINIMAL" "$SELECTION"; do
    [[ "$mode" == true ]] && modes=$((modes + 1))
done
if [[ $modes -gt 1 ]]; then
    echo "ERROR: -a|--all, -m|--minimal and -s|--selection cannot be used together."
    exit 1
fi

if [[ $modes -eq 0 ]]; then
    echo "ERROR: You must specify -a|--all, -m|--minimal or -s|--selection."
    usage
    exit 1
fi

if [[ "$INSTALL_ALL" == true ]]; then
    for flag in "${ORDER[@]}"; do SELECTED[$flag]=1; done
fi

if [[ "$INSTALL_MINIMAL" == true ]]; then
    for flag in "${MINIMAL[@]}"; do
        if [[ -z "${FUNC[$flag]:-}" ]]; then
            echo "ERROR: MINIMAL lists unknown component: $flag"
            exit 1
        fi
        SELECTED[$flag]=1
    done
fi

if [[ ${#SELECTED[@]} -eq 0 ]]; then
    echo "ERROR: Select at least one component."
    usage
    exit 1
fi

if [[ -n "${SELECTED[tldr]:-}" && -z "${SELECTED[cargo]:-}" ]]; then
    echo "ERROR: tldr requires cargo to be selected too."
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
sudo -n true 2>/dev/null || sudo -v # skip prompt if already sudo || ask for password
# Keep the sudo timestamp fresh until this script exits, so a long run
# doesn't prompt again halfway through.
while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
# --------------------------------------------------
# Installation functions
# --------------------------------------------------

install_essentials() {
    info "Installing essentials..."
    sudo apt-get install -y git curl wget gpg tmux
}

install_pyenv() {
    info "Installing pyenv"
    run_script pyenv-install.sh
}

install_uv(){
    info "Installing uv"
    curl -LsSf https://astral.sh/uv/install.sh | sh
}

install_yq(){
    info "Installing yq..."
    sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/local/bin/yq &&\
    sudo chmod +x /usr/local/bin/yq
}

install_gitlfs(){
    info "Installing git-lfs..."
    curl -fsSL https://packagecloud.io/install/repositories/github/git-lfs/script.deb.sh | sudo bash
    sudo apt-get install -y git-lfs
    git lfs install
}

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
    sudo apt install -y gnome-browser-connector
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
    info "Installing Cargo"
    curl https://sh.rustup.rs -sSf |  sh -s -- -y
}

install_tldr(){
    info "Installing Teal Deer"
    run_script tldr-install.sh
}

install_nvidia(){
    info "Installing NVIDIA drivers..."
    run_script nvidia-install.sh
}

# --------------------------------------------------
# Update
# --------------------------------------------------
info "Updating system packages..."
sudo apt-get update
sudo apt-get upgrade -y

# --------------------------------------------------
# Execute selected installations
# --------------------------------------------------

for flag in "${ORDER[@]}"; do
    if [[ -n "${SELECTED[$flag]:-}" ]]; then
        "${FUNC[$flag]}"
    fi
done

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
