# README
This is a set of scripts that makes easy for me to install a Ubuntu machine and get it ready for my needs. 

# USAGE
```
# make the scripts executable
chmod +x ./<script-name>.sh

# install everything 
./bootstrap.sh -a   # or --all
./templates.sh

# install the minimal set (essentials, uv, glab, git-lfs, vscode, docker engine, teams, claude code)
./bootstrap.sh -m   # or --minimal

# install selected 
./bootstrap.sh -s <package_name> [<package_name> ...]   # or --selection
./bootstrap.sh -s cargo tldr

# You can run a single install as
./scripts/<script-name>.sh
```
## What gets installed
Every run first does `apt-get update && apt-get upgrade -y` and ends with `apt autoremove -y`.
Components are always installed in the order of the table below, whatever order you pass them in.

| Package name (`-s`) | What it installs | How | `-m` | `-a` |
|---|---|---|:-:|:-:|
| `essentials` | git, curl, wget, gpg, tmux | apt | ✅ | ✅ |
| `nvidia` | Recommended NVIDIA driver via `ubuntu-drivers` (plus pciutils, ubuntu-drivers-common). Needs a reboot | `scripts/nvidia-install.sh` | | ✅ |
| `yq` | yq (YAML processor), latest release binary to `/usr/local/bin/yq` | GitHub release | | ✅ |
| `pyenv` | pyenv plus the build dependencies to compile Python | `scripts/pyenv-install.sh` | | ✅ |
| `uv` | uv (Python package manager), into your home | astral.sh installer | ✅ | ✅ |
| `git-lfs` | git-lfs (from the packagecloud apt repository) and runs `git lfs install` to set up its git hooks | apt (packagecloud repo) | ✅ | ✅ |
| `glab` | GitLab CLI | apt | ✅ | ✅ |
| `chrome` | Google Chrome (stable) | `scripts/chrome-install.sh` | | ✅ |
| `gnome-extensions` | GNOME Browser Connector | apt | | ✅ |
| `sublime` | Sublime Text | `scripts/sublime-install.sh` | | ✅ |
| `vscode` | Visual Studio Code | `scripts/vscode-install.sh` | ✅ | ✅ |
| `audio` | PulseAudio Volume Control (pavucontrol) | apt | | ✅ |
| `vlc` | VLC media player | apt | | ✅ |
| `docker_engine` | Docker Engine (docker-ce, CLI, containerd, buildx and compose plugins) and adds you to the `docker` group | `scripts/docker-install.sh` | ✅ | ✅ |
| `spicetify` | Nothing yet: prints a warning. Run `scripts/spicetify-install.sh` manually for Spotify + Spicetify | — | | ✅ |
| `teams` | Teams for Linux | snap | ✅ | ✅ |
| `claude_code` | Claude Code CLI, into your home | claude.ai installer | ✅ | ✅ |
| `obsidian` | Obsidian (.deb) | `scripts/obsidian-install.sh` | | ✅ |
| `cargo` | Rust toolchain (rustup, cargo) | rustup installer | | ✅ |
| `tldr` | tealdeer (`tldr`), via `cargo install`. Needs `cargo` selected too | `scripts/tldr-install.sh` | | ✅ |

- `-a, --all` installs every row.
- `-m, --minimal` installs the rows marked in the `-m` column: `essentials uv glab git-lfs vscode docker_engine teams claude_code`.
- `-s, --selection` installs only the package names you list, e.g. `./bootstrap.sh -s chrome vscode`.
- `./bootstrap.sh -h` prints the same list from the script itself.
- `./templates.sh` (separate, not part of any option) copies everything in `templates/` to `~/Templates`, so the files show up in the file manager's "New Document" menu.

Run as your normal user, not with `sudo`: the script calls `sudo` itself for the steps that need root (apt, snap, writing to /etc and /usr/local/bin) and asks for your password once. Per-user tools (pyenv, claude code, templates) install into your home.

Optionally, convert old `.list` apt sources to the deb822 `.sources` format.
**Only on Ubuntu 26.04 (or 25.10+)**: `modernize-sources` needs apt 3.x and fails on 24.04 with `E: Invalid operation modernize-sources`.
Note: it may duplicate existing sources, so check `/etc/apt/sources.list.d/` afterwards.
```
sudo apt modernize-sources
```

## Git alias and config
Aliases are stored under the file /.gitconfig
```
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.sw switch
git config --global alias.ci commit
git config --global alias.st status
```
```
git config --global user.name "<username>"
git config --global user.email "<email>"
# check if they are set
git config --global user.name
git config --global user.email
```

## Chore list 
Target to automate:
- gnome configuration

Tested releases:
- Ubuntu26.06 LTS (AMD64)
- Ubuntu24.04 LTS (Docker devcontainer)

TODO:
- [Urgent] INSTALL UBUNTU DRIVERS AND NVIDIA DRIVERS (Not tested)
- Replace `apt` with `apt-get` in the scripts: `apt` is meant for interactive use and its command-line interface may change between versions, so scripts should use `apt-get`. References:
  - [apt(8) man page (Ubuntu Noble)](https://manpages.ubuntu.com/manpages/noble/man8/apt.8.html)
  - [Docker build best practices](https://docs.docker.com/build/building/best-practices/)
- current version supports eng systems, migrate to locale agnostic commands. `xgd-user-dir DOWNLOAD`

