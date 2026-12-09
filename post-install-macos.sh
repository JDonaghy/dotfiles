#!/bin/bash
# Apple Silicon only (Homebrew at /opt/homebrew).

set -e

if ! command -v brew &>/dev/null; then
  NONINTERACTIVE=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# CLI tools that post-install.sh installs via apt on Linux
brew install \
  cmake \
  fd \
  git \
  nmap \
  python \
  ripgrep \
  tmux \
  vim

# alacritty's cask is disabled by Homebrew (fails macOS Gatekeeper as of
# 2026-09-01); install it manually from https://github.com/alacritty/alacritty/releases
# if/when you want it here.
brew install --cask keepassxc

pushd "$HOME"
rm -rf .bash_profile .bash_logout .bashrc .zprofile .zshrc .tmux .p10k.zsh .config/nvim Brewfile
pushd src/dotfiles
stow -t ~ nvim
stow -t ~ bash
stow -t ~ zsh
stow -t ~ tmux
stow -t ~ brew
stow -t ~ powerlevel10k
popd
popd

brew bundle install --file "$HOME/src/dotfiles/brew/Brewfile"

rm -rf ~/.oh-my-zsh
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
mkdir -p ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
ln -sf "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" "${HOME}/powerlevel10k"
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
