# Linux (Ubuntu, Fedora, Arch)

Tudo que dá pra fazer num Linux de verdade (fora do WSL) com o `install.sh`. Volta pro [README](../readme.md).

## Índice

- [1. Instalar tudo num Linux novo](#1-instalar-tudo-num-linux-novo)
- [2. Aplicar só os dotfiles](#2-aplicar-só-os-dotfiles)
- [3. Placa de vídeo e driver](#3-placa-de-vídeo-e-driver)
- [4. Apps com janela](#4-apps-com-janela)
- [5. NAS](#5-nas)
- [6. Atualizar](#6-atualizar)
- [7. Comandos do dia a dia](#7-comandos-do-dia-a-dia)
- [8. Tudo que instala no Linux](#8-tudo-que-instala-no-linux)
- [9. Arquivos ligados ao repositório](#9-arquivos-ligados-ao-repositório)

## 1. Instalar tudo num Linux novo

**Onde:** terminal

```bash
sudo apt update && sudo apt install -y curl    # Ubuntu / Debian
sudo dnf install -y curl                       # Fedora
sudo pacman -S --needed curl                   # Arch
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

| Linha | O que faz |
|---|---|
| `apt` / `dnf` / `pacman` | instala o `curl` (use só a linha da sua distro) |
| `bash -c "$(curl … bootstrap.sh)"` | baixa e roda o `bootstrap.sh`: instala o git se faltar, clona em `~/configfiles` e abre o menu |

Depois: `exec bash -l` e escolha a fonte **JetBrainsMono Nerd Font** nas preferências do terminal.

## 2. Aplicar só os dotfiles

```bash
~/configfiles/install.sh --only dotfiles,maquina
exec bash -l
```

Liga bash, git, Vim, Neovim, tmux e Spacemacs ao repositório e pergunta o e-mail do git e os logins desta máquina.

## 3. Placa de vídeo e driver

```bash
~/configfiles/install.sh --only hardware
```

| Placa | O que acontece |
|---|---|
| NVIDIA sem driver | pergunta e instala: Ubuntu `ubuntu-drivers install`; Fedora habilita o RPM Fusion e instala `akmod-nvidia`; Arch `nvidia-open nvidia-utils`. Reinicie depois |
| NVIDIA com driver | mostra a versão (`nvidia-smi`) |
| AMD | driver do kernel; instala Mesa/Vulkan (`mesa-vulkan-drivers` / `vulkan-radeon`) |
| Intel | driver do kernel; instala Mesa/Vulkan e o driver de vídeo da Intel |
| Firmware | `fwupdmgr` avisa se tem atualização da placa-mãe, SSD etc. |

## 4. Apps com janela

```bash
~/configfiles/install.sh --only apps
```

Instala pelo **Flatpak** (Flathub, funciona igual em Ubuntu, Fedora e Arch): Chrome, VS Code, Discord, Telegram, Slack,
Zoom, Thunderbird, Spotify, TIDAL Hi-Fi (não oficial), OBS, VLC, Audacity, LMMS, MuseScore, Steam, osu!lazer, Stremio,
Postman, Beekeeper Studio, Insomnia, KeePassXC, GIMP e Transmission. Também instala o **Docker** da distro e te põe no
grupo `docker` (vale no próximo login).

Sem versão pra Linux: Claude (app), Dia, Notion e Office (use no navegador), Roblox, Visual Studio, League of Legends,
Muse Hub, Ableton e rekordbox.

## 5. NAS

```bash
~/configfiles/install.sh --only nas
nas mount
```

Mesmas perguntas do WSL ([wsl.md](wsl.md#5-nas-no-wsl)); aqui pode responder **sim** ao fstab pra montar ao ligar.

## 6. Atualizar

```bash
cd ~/configfiles && git pull && ./install.sh
exec bash -l
./install.sh --doctor
```

| Linha | O que faz |
|---|---|
| `git pull` | baixa a versão nova do repositório (os links já apontam pra ele, então bash/git/vim mudam na hora) |
| `./install.sh` | instala itens novos; o que já está instalado é pulado |
| `exec bash -l` | recarrega o terminal |
| `./install.sh --doctor` | confere se ficou tudo certo |

Se o `git pull` reclamar de *local changes*: `git status` e `git restore <arquivo>` no que você mexeu na mão.

O alias `update` atualiza o sistema com o gerenciador certo (`apt`, `dnf` ou `pacman`).

## 7. Comandos do dia a dia

| Comando | O que faz |
|---|---|
| `~/configfiles/install.sh` | abre o menu (↑↓ ou `j`/`k` movem, espaço marca, `a`/`n` tudo/nada, Enter instala, `q` sai) |
| `~/configfiles/install.sh --list` | lista os itens deste sistema |
| `~/configfiles/install.sh --only node,ai` | instala só esses, sem menu |
| `~/configfiles/install.sh --all` | tudo que existe pra este sistema |
| `~/configfiles/install.sh --dry-run` | mostra cada comando que rodaria, sem rodar |
| `~/configfiles/install.sh -y` | aceita as perguntas com a resposta padrão |
| `~/configfiles/install.sh --doctor` | só confere: links, programas, fonte, terminfo, área de transferência, e-mail do git, tokens |
| `exec bash -l` | recarrega o terminal com a config nova |
| `nas mount` / `status` / `open` / `umount` | monta, mostra, abre e desmonta as pastas do NAS |
| `segredo set NOME` / `ls` / `get` / `rm` / `check` | guarda e confere tokens em `~/.secrets` (permissão 600) |

## 8. Tudo que instala no Linux

Cada item do menu do `install.sh`, o que ele instala e **como** (no Linux):

| Item | Padrão | O que instala | Como |
|---|:-:|---|---|
| `dotfiles` | ✅ | links do repositório no seu home (tabela abaixo) e cria `~/.gitconfig.local` | `ln -s`; o que existia vai pra `~/.dotfiles-backup/<data>/` |
| `maquina` | ✅ | e-mail do git desta máquina, login do gh/glab no git, Docker/tmux/Discord no Emacs, segredos | perguntas; grava em `~/.gitconfig.local`, `~/.bashrc.local`, `~/.spacemacs.local.el` |
| `base` | ✅ | ferramentas de terminal (lista por gerenciador abaixo) | apt / dnf / pacman |
| `prompt` | ✅ | Starship + JetBrainsMono Nerd Font | script oficial do Starship + fonte baixada pra `~/.local/share/fonts` |
| `node` | ✅ | nvm + Node LTS + pnpm + bun | script oficial do nvm (sem mexer no bashrc), `nvm install --lts`, `npm i -g pnpm bun` |
| `ai` | ✅ | Claude Code + ponte ACP pro Emacs | `curl -fsSL https://claude.ai/install.sh \| bash` + `npm i -g @agentclientprotocol/claude-agent-acp` |
| `python` | ✅ | Python 3, pipx, uv | pacotes da distro + script oficial do uv |
| `rust` | ✅ | rustup + toolchain estável | `curl https://sh.rustup.rs \| sh -s -- -y --no-modify-path` |
| `clojure` | ✅ | Java, Clojure CLI, Leiningen, rlwrap | Arch/Manjaro: tudo pelo pacman; outros: JDK da distro + script oficial do Clojure + `lein` em `~/.local/bin` |
| `go` | | Go mais novo + gopls e gotags | Arch/Manjaro: `pacman -S go`; outros: tarball oficial em `/usr/local/go`; + `go install` |
| `emacs` | | Emacs + Spacemacs + servidores de linguagem (typescript@6, typescript-language-server, pyright, yaml-language-server, dockerfile-language-server-nodejs, prettier), rust-analyzer, clj-kondo | pacote `emacs` da distro (Arch no Wayland: `emacs-wayland`, trocando o `emacs-nox`) e pacotes do Spacemacs já baixados; `git clone` do Spacemacs em `~/.emacs.d`; `npm i -g` |
| `apps` | ✅ | apps com janela (lista abaixo) + Docker | Flatpak (Flathub) + Docker da distro |
| `hardware` | ✅ | driver da placa de vídeo e firmware | NVIDIA: `ubuntu-drivers install` / RPM Fusion `akmod-nvidia` / `nvidia-open`; AMD/Intel: Mesa e Vulkan; `fwupdmgr` |
| `nas` | | comando `nas` + pastas do NAS em `~/nas` | `cifs-utils`; senha em `~/.config/nas/credentials` (600) |
| `tailscale` | | Tailscale | script oficial |
| `ghostty` | ✅ | terminal Ghostty | Arch/Manjaro: `pacman -S ghostty` |
| `ratty` | | terminal Ratty | Arch/Manjaro: `pacman -S ratty`; outros: `cargo install --locked ratty` |

**Item `base` por gerenciador:**

| Gerenciador | Pacotes |
|---|---|
| Ubuntu/Debian (`apt`) | git git-lfs curl wget ca-certificates gnupg unzip zip build-essential vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy gh glab bind9-dnsutils wl-clipboard xclip |
| Fedora (`dnf`) | git git-lfs curl wget gnupg2 unzip zip gcc make vim-enhanced neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch gh glab bind-utils wl-clipboard xclip |
| Arch (`pacman`) | git git-lfs curl wget gnupg unzip zip base-devel vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy github-cli glab bind wl-clipboard xclip |

**Flatpak (item `apps`; o que a distro já instalou é pulado):** `com.brave.Browser`, `com.yubico.yubioath`, `org.kde.ksudoku`, `com.google.Chrome`, `com.visualstudio.code`, `com.discordapp.Discord`, `org.telegram.desktop`,
`com.slack.Slack`, `us.zoom.Zoom`, `org.mozilla.thunderbird_esr`, `com.spotify.Client`, `com.mastermindzh.tidal-hifi`,
`com.obsproject.Studio`, `org.videolan.VLC`, `org.audacityteam.Audacity`, `io.lmms.LMMS`, `org.musescore.MuseScore`,
`com.valvesoftware.Steam`, `sh.ppy.osu`, `com.stremio.Stremio`, `com.getpostman.Postman`, `io.beekeeperstudio.Studio`,
`rest.insomnia.Insomnia`, `org.keepassxc.KeePassXC`, `org.gimp.GIMP`, `com.transmissionbt.Transmission`.
**Docker:** `docker.io docker-compose-v2` (Ubuntu), `moby-engine docker-compose` (Fedora), `docker docker-compose` (Arch).

## 9. Arquivos ligados ao repositório

| Arquivo no repositório | Vira |
|---|---|
| `bash/bashrc` | `~/.bashrc` |
| `bash/bash_profile` | `~/.bash_profile` |
| `git/gitconfig` | `~/.gitconfig` |
| `git/gitignore_global` | `~/.gitignore_global` |
| `vim/vimrc` | `~/.vimrc` |
| `vim/init.vim` | `~/.config/nvim/init.vim` |
| `editors/editorconfig` | `~/.editorconfig` |
| `editors/spacemacs` | `~/.spacemacs` |
| `tmux/tmux.conf` | `~/.tmux.conf` |
| `terminal/ghostty` | `~/.config/ghostty/config` |
| `terminal/ratty.toml` | `~/.config/ratty/ratty.toml` |
| `bin/nas` | `~/.local/bin/nas` |
| `bin/segredo` | `~/.local/bin/segredo` |
