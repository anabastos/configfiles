# WSL (Linux dentro do Windows)

O terminal de desenvolvimento no Windows: Ubuntu ou Arch rodando no WSL, com o mesmo bash, git, Vim, Spacemacs e
prompt do Mac e do Linux. Os programas do Windows estão em [windows.md](windows.md). Volta pro [README](../readme.md).

## Índice

- [1. Instalar o WSL com Ubuntu](#1-instalar-o-wsl-com-ubuntu)
- [2. Instalar o WSL com Arch](#2-instalar-o-wsl-com-arch)
- [3. Aplicar os configfiles](#3-aplicar-os-configfiles)
- [4. Atualizar depois de um merge](#4-atualizar-depois-de-um-merge)
- [5. NAS no WSL](#5-nas-no-wsl)
- [6. Onde rodar cada coisa](#6-onde-rodar-cada-coisa)
- [7. Comandos do dia a dia](#7-comandos-do-dia-a-dia)
- [8. Tudo que instala no WSL](#8-tudo-que-instala-no-wsl)
- [9. Arquivos ligados ao repositório](#9-arquivos-ligados-ao-repositório)
- [10. Problemas comuns](#10-problemas-comuns)

## 1. Instalar o WSL com Ubuntu

**Onde:** PowerShell

```powershell
wsl --install -d Ubuntu
```

`wsl --install` liga o WSL e `-d Ubuntu` escolhe a distribuição. Reinicie se pedir, abra **Ubuntu** no menu Iniciar e
crie usuário e senha (essa senha é a do `sudo`). Siga pro [3](#3-aplicar-os-configfiles).

## 2. Instalar o WSL com Arch

**Onde:** PowerShell

```powershell
wsl --install archlinux
```

O Arch oficial abre como **root** e sem `sudo`. Não rode o instalador como root (ele configuraria a pasta do root).
**Onde:** dentro do Arch, ainda como root (troque `ana` pelo nome que quiser):

```bash
pacman -Syu --needed sudo vim
useradd -m -G wheel ana && passwd ana
echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/wheel
printf '[user]\ndefault=ana\n' >> /etc/wsl.conf
```

| Linha | O que faz |
|---|---|
| `pacman -Syu --needed sudo vim` | atualiza o sistema e instala `sudo` e `vim` |
| `useradd -m -G wheel ana` | cria a usuária `ana` com pasta própria, no grupo `wheel` (administradores) |
| `passwd ana` | define a senha (é a do `sudo`) |
| `echo '%wheel …' > /etc/sudoers.d/wheel` | deixa o grupo `wheel` usar `sudo` |
| `printf '[user]\ndefault=ana\n' >> /etc/wsl.conf` | faz o WSL entrar como `ana` em vez de root |

**Onde:** PowerShell: `wsl --terminate archlinux` (desliga o Arch pra ele ler o `wsl.conf`). Abra o Arch de novo: o
prompt muda de `#` pra `$`. Siga pro [3](#3-aplicar-os-configfiles).

## 3. Aplicar os configfiles

**Onde:** terminal do WSL (já como você, não root)

```bash
sudo apt update && sudo apt install -y git curl        # Ubuntu
sudo pacman -Syu --needed git curl                     # Arch
git clone https://github.com/anabastos/configfiles ~/configfiles
~/configfiles/install.sh
exec bash -l
~/configfiles/install.sh --doctor
```

| Linha | O que faz |
|---|---|
| `apt` / `pacman` | instala `git` e `curl` (use só a linha da sua distro) |
| `git clone … ~/configfiles` | baixa o repositório pra `~/configfiles` |
| `~/configfiles/install.sh` | abre o menu; os itens marcados já bastam |
| `exec bash -l` | recarrega o terminal com prompt, arte e aliases novos |
| `--doctor` | confere se está tudo certo |

A **fonte** é a do Windows Terminal: o item de prompt do Windows já troca pra JetBrainsMono Nerd Font
([windows.md](windows.md#3-prompt-bonito-no-powershell-e-no-cmd)).

## 4. Atualizar depois de um merge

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

## 5. NAS no WSL

```bash
~/configfiles/install.sh --only nas
nas mount && nas status
```

| Pergunta | Resposta |
|---|---|
| Endereço | `192.168.15.9` (sem `http://`) |
| Usuário | o login do NAS |
| Pastas do NAS | Enter: `sharedmusic projects backup` (**nomes** das pastas lá no NAS, não caminhos) |
| Montar em | Enter: `~/nas` (pasta do Linux onde o NAS aparece) |
| Montar ao ligar (fstab)? | **não** (se o NAS estiver desligado, o WSL demora pra abrir) |

Se o NAS já estiver mapeado no Windows, ele também aparece em `/mnt/m`, `/mnt/p` e `/mnt/b`.

## 6. Onde rodar cada coisa

| Pra quê | Onde |
|---|---|
| Vim, Neovim, Spacemacs, git, Claude Code, linguagens | **WSL** (o Emacs abre em janela própria pelo WSLg) |
| Ableton, rekordbox, jogos, apps | Windows |
| Arquivos do NAS | Windows (`M:`, `P:`, `B:`) ou WSL (`~/nas`) |

- Projetos **dentro do Linux** (`~/code/...`): em `/mnt/c` ou `~/nas` git e editores ficam lentos.
- Arquivos do WSL pelo Explorador: `\\wsl$\archlinux\home\ana` (ou `\\wsl$\Ubuntu\home\...`).
- `win` vai pra sua pasta do Windows, `windown` pra Downloads; `code .` abre no VS Code do Windows; `o arquivo` abre no Windows.
- O git do WSL usa o login do GitHub salvo no Windows (Git Credential Manager): não pede senha no `push`.
- Área de transferência: `echo oi | c` copia pro Windows (pelo `clip.exe`).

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

## 8. Tudo que instala no WSL

Cada item do menu do `install.sh`, o que ele instala e **como** (no WSL):

| Item | Padrão | O que instala | Como |
|---|:-:|---|---|
| `dotfiles` | ✅ | links do repositório no seu home (tabela abaixo) e cria `~/.gitconfig.local` | `ln -s`; o que existia vai pra `~/.dotfiles-backup/<data>/` |
| `maquina` | ✅ | e-mail do git desta máquina, login do gh/glab no git, Docker/tmux/Discord no Emacs, segredos | perguntas; grava em `~/.gitconfig.local`, `~/.bashrc.local`, `~/.spacemacs.local.el` |
| `base` | ✅ | ferramentas de terminal (lista por gerenciador abaixo) | apt / dnf / pacman |
| `prompt` | ✅ | Starship + JetBrainsMono Nerd Font | script oficial do Starship; a fonte é a do Windows Terminal |
| `node` | ✅ | nvm + Node LTS + pnpm + bun | script oficial do nvm (sem mexer no bashrc), `nvm install --lts`, `npm i -g pnpm bun` |
| `ai` | ✅ | Claude Code + ponte ACP pro Emacs | `curl -fsSL https://claude.ai/install.sh \| bash` + `npm i -g @agentclientprotocol/claude-agent-acp` |
| `python` | ✅ | Python 3, pipx, uv | pacotes da distro + script oficial do uv |
| `rust` | ✅ | rustup + toolchain estável | `curl https://sh.rustup.rs \| sh -s -- -y --no-modify-path` |
| `clojure` | ✅ | Java, Clojure CLI, Leiningen, rlwrap | JDK da distro + script oficial do Clojure + `lein` em `~/.local/bin` |
| `go` | | Go mais novo + gopls e gotags | tarball oficial em `/usr/local/go` + `go install` |
| `emacs` | | Emacs + Spacemacs + servidores de linguagem (typescript@6, typescript-language-server, pyright, yaml-language-server, dockerfile-language-server-nodejs, prettier), rust-analyzer, clj-kondo | pacote `emacs` da distro; `git clone` do Spacemacs em `~/.emacs.d`; `npm i -g` |
| `hardware` | ✅ | nada pra instalar: a placa de vídeo é a do Windows | mostra a NVIDIA se o WSL enxergar; drivers pelo [Windows](windows.md#4-placa-de-vídeo-e-drivers) |
| `nas` | | comando `nas` + pastas do NAS em `~/nas` | `cifs-utils`; senha em `~/.config/nas/credentials` (600) |

No WSL não aparecem `apps` (apps com janela ficam no Windows), `musica` (só Mac) e `tailscale` (use o do Windows).

**Item `base` por gerenciador:**

| Gerenciador | Pacotes |
|---|---|
| Ubuntu/Debian (`apt`) | git git-lfs curl wget ca-certificates gnupg unzip zip build-essential vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy gh glab bind9-dnsutils wl-clipboard xclip |
| Fedora (`dnf`) | git git-lfs curl wget gnupg2 unzip zip gcc make vim-enhanced neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch gh glab bind-utils wl-clipboard xclip |
| Arch (`pacman`) | git git-lfs curl wget gnupg unzip zip base-devel vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy github-cli glab bind wl-clipboard xclip |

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
| `terminal/ratty.toml` | `~/.config/ratty/ratty.toml` |
| `bin/nas` | `~/.local/bin/nas` |
| `bin/segredo` | `~/.local/bin/segredo` |

Fora do repositório (só desta máquina): `~/.gitconfig.local`, `~/.bashrc.local`, `~/.spacemacs.local.el`,
`~/.tmux.local.conf`, `~/.secrets`, `~/.config/nas/`.

## 10. Problemas comuns

| Sintoma | Solução |
|---|---|
| Arch abre como `root` | normal na primeira vez: [2](#2-instalar-o-wsl-com-arch) |
| `--doctor` diz que falta a fonte | instale a fonte no **Windows** ([windows.md](windows.md#3-prompt-bonito-no-powershell-e-no-cmd)) |
| Ícone do prompt por cima do nome | `git pull` (já corrigido) e confira a fonte do Windows Terminal |
| `nas mount` não monta | `ping -c 3 192.168.15.9`; se não responder, o NAS mudou de IP (fixe no roteador) |
| `git pull` reclama de *local changes* | `git status` e `git restore <arquivo>` |
| Emacs sem a fonte Victor Mono | instale a fonte **dentro do Linux** (`pacman -Ss victor`); o Emacs do WSL não vê as do Windows |
