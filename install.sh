#!/usr/bin/env bash
set -e

echo "[+] Updating system"
sudo apt update

echo "[+] Installing core packages"
sudo apt install -y \
  alacritty \
  tmux \
  zsh \
  git \
  curl \
  wget \
  bat \
  btop \
  fonts-jetbrains-mono

echo "[+] Setting Zsh as default shell"
chsh -s /usr/bin/zsh || true

echo "[+] Installing Oh My Zsh (auto yes)"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo "[+] Installing Zsh plugins"
git clone https://github.com/zsh-users/zsh-autosuggestions \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>/dev/null || true

git clone https://github.com/zsh-users/zsh-syntax-highlighting \
  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>/dev/null || true

echo "[+] Installing Powerlevel10k"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "$HOME/powerlevel10k" 2>/dev/null || true

echo "[+] Installing FZF"
if [ ! -d "$HOME/.fzf" ]; then
  git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
  "$HOME/.fzf/install" --all
fi

echo "[+] Creating FZF preview helper"
cat << 'EOF' > "$HOME/.fzf-preview.sh"
#!/usr/bin/env bash
batcat --style=numbers --color=always "$1" 2>/dev/null || cat "$1"
EOF
chmod +x "$HOME/.fzf-preview.sh"

echo "[+] Updating ~/.zshrc safely"

# Ensure Oh My Zsh is sourced
grep -q "oh-my-zsh.sh" ~/.zshrc || echo 'source ~/.oh-my-zsh/oh-my-zsh.sh' >> ~/.zshrc

# Ensure plugins are correct (single block)
sed -i 's/^plugins=(.*/plugins=(git zsh-autosuggestions)/' ~/.zshrc

# Powerlevel10k
grep -q "powerlevel10k.zsh-theme" ~/.zshrc || \
  echo 'source ~/powerlevel10k/powerlevel10k.zsh-theme' >> ~/.zshrc

# Syntax highlighting must be last
grep -q "zsh-syntax-highlighting.zsh" ~/.zshrc || \
  echo 'source ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' >> ~/.zshrc

# Aliases
grep -q "alias bat=" ~/.zshrc || echo 'alias bat="batcat"' >> ~/.zshrc
grep -q "alias ff=" ~/.zshrc || echo 'alias ff="fzf --preview '\''~/.fzf-preview.sh {}'\''"' >> ~/.zshrc

echo "[+] Moving existing .tmux.conf to home (if present)"
if [ -f "./.tmux.conf" ]; then
  mv ./.tmux.conf "$HOME/.tmux.conf"
fi

echo "[+] Installing TPM (tmux plugin manager)"
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  git clone https://github.com/tmux-plugins/tpm \
    "$HOME/.tmux/plugins/tpm"
fi

echo "[+] Finished"
echo "======================================"
echo "NEXT STEPS:"
echo "1) Reboot: sudo reboot"
echo "2) Open Alacritty"
echo "3) Run: p10k configure"
echo "4) Start tmux"
echo "5) Press: Ctrl + Space then Shift + i"
echo "======================================"
