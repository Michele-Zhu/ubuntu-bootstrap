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

