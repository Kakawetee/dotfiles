#!/usr/bin/env bash
# Enlaza los dotfiles con GNU stow.
# Uso: clonar el repo en ~/dotfiles y ejecutar ./install.sh
set -e
cd "$(dirname "$0")"

mkdir -p ~/.local/bin

# config -> ~/.config   zsh -> ~/.zshrc     git -> ~/.gitconfig
stow -t ~ config zsh git wallpapers

# bin -> ~/.local/bin   (vpn.sh)
stow -t ~/.local/bin bin
