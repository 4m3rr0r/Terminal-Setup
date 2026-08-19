#!/usr/bin/env bash
set -e

echo
echo "======================================"
echo " Pentesting Terminal Setup "
echo "======================================"
echo

if [ ! -f /etc/os-release ]; then
    echo "[!] Cannot detect operating system."
    exit 1
fi

source /etc/os-release

OS_ID="${ID:-unknown}"
OS_LIKE="${ID_LIKE:-}"

if [ "$OS_ID" = "kali" ]; then
    OS_TYPE="kali"
elif [ "$OS_ID" = "ubuntu" ]; then
    OS_TYPE="ubuntu"
elif [[ "$OS_LIKE" == *"debian"* ]]; then
    OS_TYPE="debian"
else
    OS_TYPE="unknown"
fi

echo "[+] Detected OS: $PRETTY_NAME"
echo "[+] Setup type: $OS_TYPE"
echo

if [ "$OS_TYPE" = "unknown" ]; then
    echo "[!] Unsupported operating system."
    echo "[!] This script supports Ubuntu, Kali Linux and Debian-based systems."
    exit 1
fi

echo "[+] Updating package lists..."
sudo apt update

if [ "$OS_TYPE" = "kali" ]; then
    echo "[+] Kali Linux detected."
    echo "[+] Performing full upgrade..."
    sudo apt full-upgrade -y
elif [ "$OS_TYPE" = "ubuntu" ]; then
    echo "[+] Ubuntu detected."
    echo "[+] Performing normal upgrade..."
    sudo apt upgrade -y
else
    echo "[+] Debian-based system detected."
    echo "[+] Performing normal upgrade..."
    sudo apt upgrade -y
fi

echo
echo "[+] Installing core packages..."

sudo apt install -y \
    alacritty \
    tmux \
    zsh \
    git \
    curl \
    wget \
    bat \
    btop \
    fonts-jetbrains-mono \
    fzf

echo
echo "[+] Setting Zsh as default shell..."

ZSH_PATH="$(command -v zsh)"

if [ -n "$ZSH_PATH" ]; then
    chsh -s "$ZSH_PATH" || true
else
    echo "[!] Zsh was not found."
fi

echo
echo "[+] Installing Oh My Zsh..."

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no \
    CHSH=no \
    KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
    echo "[+] Oh My Zsh already installed."
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo
echo "[+] Installing zsh-autosuggestions..."

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone \
        https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
    echo "[+] zsh-autosuggestions already installed."
fi

echo
echo "[+] Installing zsh-syntax-highlighting..."

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone \
        https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
    echo "[+] zsh-syntax-highlighting already installed."
fi

echo
echo "[+] Installing Powerlevel10k..."

if [ ! -d "$HOME/powerlevel10k" ]; then
    git clone --depth=1 \
        https://github.com/romkatv/powerlevel10k.git \
        "$HOME/powerlevel10k"
else
    echo "[+] Powerlevel10k already installed."
fi

echo
echo "[+] Configuring FZF..."

if command -v fzf >/dev/null 2>&1; then
    echo "[+] FZF found: $(fzf --version)"
else
    echo "[!] FZF installation failed."
    exit 1
fi

echo
echo "[+] Creating FZF preview helper..."

cat > "$HOME/.fzf-preview.sh" <<'EOF'
#!/usr/bin/env bash

if command -v batcat >/dev/null 2>&1; then
    batcat --style=numbers --color=always "$1" 2>/dev/null || cat "$1"
elif command -v bat >/dev/null 2>&1; then
    bat --style=numbers --color=always "$1" 2>/dev/null || cat "$1"
else
    cat "$1"
fi
EOF

chmod +x "$HOME/.fzf-preview.sh"

echo
echo "[+] Configuring ~/.zshrc..."

touch "$HOME/.zshrc"

if ! grep -q 'oh-my-zsh.sh' "$HOME/.zshrc"; then
    echo 'source "$HOME/.oh-my-zsh/oh-my-zsh.sh"' >> "$HOME/.zshrc"
fi

if grep -q '^plugins=' "$HOME/.zshrc"; then
    sed -i \
        's/^plugins=.*/plugins=(git zsh-autosuggestions)/' \
        "$HOME/.zshrc"
else
    echo 'plugins=(git zsh-autosuggestions)' >> "$HOME/.zshrc"
fi

if ! grep -q 'powerlevel10k.zsh-theme' "$HOME/.zshrc"; then
    echo 'source "$HOME/powerlevel10k/powerlevel10k.zsh-theme"' >> "$HOME/.zshrc"
fi

if ! grep -q 'alias bat=' "$HOME/.zshrc"; then
    echo 'alias bat="batcat"' >> "$HOME/.zshrc"
fi

if ! grep -q 'alias ff=' "$HOME/.zshrc"; then
    echo 'alias ff='\''fzf --preview "$HOME/.fzf-preview.sh {}"'\''' >> "$HOME/.zshrc"
fi

if ! grep -q 'zsh-syntax-highlighting.zsh' "$HOME/.zshrc"; then
    echo 'source "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"' >> "$HOME/.zshrc"
fi

echo
echo "[+] Installing tmux configuration..."

if [ -f "./.tmux.conf" ]; then
    cp "./.tmux.conf" "$HOME/.tmux.conf"
    echo "[+] .tmux.conf copied to $HOME/.tmux.conf"
else
    echo "[+] No local .tmux.conf found."
    echo "[+] Skipping tmux configuration."
fi

echo
echo "[+] Installing TPM..."

mkdir -p "$HOME/.tmux/plugins"

if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    git clone \
        https://github.com/tmux-plugins/tpm \
        "$HOME/.tmux/plugins/tpm"
else
    echo "[+] TPM already installed."
fi

echo
echo "======================================"
echo " Installation Complete!"
echo "======================================"
echo
echo "Detected OS:"
echo "  $PRETTY_NAME"
echo
echo "Installed:"
echo "  ✓ Zsh"
echo "  ✓ Oh My Zsh"
echo "  ✓ Powerlevel10k"
echo "  ✓ zsh-autosuggestions"
echo "  ✓ zsh-syntax-highlighting"
echo "  ✓ FZF"
echo "  ✓ bat"
echo "  ✓ btop"
echo "  ✓ tmux"
echo "  ✓ TPM"
echo "  ✓ Alacritty"
echo
echo "NEXT STEPS:"
echo
echo "1) Reload Zsh:"
echo "   exec zsh"
echo
echo "2) Configure Powerlevel10k:"
echo "   p10k configure"
echo
echo "3) Start tmux:"
echo "   tmux"
echo
echo "4) Install tmux plugins:"
echo "   Ctrl + Space, then Shift + I"
echo
echo "5) Test FZF:"
echo "   ff"
echo
echo "6) Test bat:"
echo "   bat /etc/hosts"
echo
echo "======================================"
