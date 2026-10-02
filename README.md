# Pentesting Terminal Setup

A **one-shot Bash setup script** to set up a **professional pentesting terminal environment** on Ubuntu/Kali Linux.

This repository installs and configures a **fast, reproducible, and SSH-safe workflow** used by penetration testers, red teamers, and CTF players.

<img width="1529" height="709" alt="image" src="https://github.com/user-attachments/assets/8d3c8507-c18a-471a-a58d-a8019ace23c9" />
---

## What This Script Sets Up

```
Alacritty
 └── tmux (persistent sessions)
      └── Zsh
           └── Oh My Zsh
                └── Powerlevel10k
```

### Included Tools

- **Alacritty** – GPU-accelerated terminal emulator  
- **tmux** – terminal multiplexer with session reattachment  
- **Zsh** – interactive shell  
- **Oh My Zsh** – Zsh framework  
- **Powerlevel10k** – fast, informative prompt  
- **zsh-autosuggestions** – command suggestions from history  
- **zsh-syntax-highlighting** – real-time command highlighting  
- **FZF** – fuzzy finder with file preview  
- **bat (batcat)** – syntax-highlighted `cat` replacement  
- **btop** – modern system monitor  
- **JetBrains Mono Nerd Font** – icons & glyph support  

✔ Uses your **existing `.tmux.conf`** (does not overwrite it)  
✔ Designed to be **reusable on new VMs / VPS**  
✔ Safe to version-control  

---

## Supported Systems

- Ubuntu 22.04+
- Kali Linux
- Debian-based distributions

>  Not tested on Arch, Fedora, or macOS.

---

##  Installation

###  Clone the repository

```bash
git clone https://github.com/4m3rr0r/Pentesting-Terminal-Setup.git
cd Pentesting-Terminal-Setup
```

### Run the setup script

```bash
chmod +x install.sh
./install.sh
```

### Reboot (important)

```bash
sudo reboot
```

---

##  Post-Install Steps (Required)

### Configure Powerlevel10k

```bash
p10k configure
```

Recommended options:
- Unicode
- Nerd Font
- Show username@hostname
- Lean or Classic prompt

### Install tmux plugins

```bash
tmux
```

Then press:

```
Ctrl + Space
Shift + i
```

---

## tmux Key Bindings

| Action | Shortcut |
|------|---------|
| Prefix | Ctrl + Space |
| Vertical split | Prefix + x |
| Horizontal split | Prefix + y |
| Move panes | h j k l |
| Detach session | Prefix + d |
| Reload config | Prefix + r |

---

## Useful Aliases

| Alias | Description |
|----|----|
| `ff` | FZF file finder with preview |
| `bat` | Syntax-highlighted file viewer |
| `btop` | System monitor |

---

## Why This Setup?

- Persistent tmux sessions survive SSH drops
- Same environment on every server
- Fast terminal redraw (GPU accelerated)
- Keyboard-driven workflow
- Minimal GUI dependency

Ideal for:
- penetration testing
- red teaming
- CTFs
- long-running SSH/VPS work

---

## Notes

- `chsh` changes the default shell but applies after reboot
- On Debian/Ubuntu, `bat` binary is named `batcat` (alias included)
- FZF preview automatically uses `batcat`

---

