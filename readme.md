# configfiles

Meus dotfiles (bash, git, vim, Spacemacs, Starship) e instaladores pra deixar uma máquina pronta do zero.
Funciona em **Windows** (programas pelo winget + terminal no WSL), **Linux** (Ubuntu/Debian, Fedora, Arch) e **macOS**.
Todos os instaladores podem rodar de novo quantas vezes quiser: o que já está instalado é pulado.

> 📖 **Guia interativo:** [`docs/index.html`](docs/index.html): escolha o sistema, marque o que quer e copie os comandos.

**Guia completo de cada sistema** (tudo que dá pra fazer, cada comando explicado e tudo que é instalado e como):

| [🪟 Windows](docs/windows.md) | [🐧 WSL](docs/wsl.md) | [🐧 Linux](docs/linux.md) | [🍎 Mac](docs/mac.md) |
|:-:|:-:|:-:|:-:|
| winget, drivers, NAS, prompt do PowerShell/cmd | Ubuntu ou Arch no Windows | Ubuntu, Fedora, Arch | Homebrew |

Abaixo, as receitas rápidas de cada sistema.

## Índice

- [1. Windows](#1-windows)
   - [1.1 Instalar tudo num Windows novo](#11-instalar-tudo-num-windows-novo)
   - [1.2 Aplicar só o prompt no PowerShell e no cmd](#12-aplicar-só-o-prompt-no-powershell-e-no-cmd)
   - [1.3 Instalar só alguns programas](#13-instalar-só-alguns-programas)
   - [1.4 Conferir placa de vídeo e drivers](#14-conferir-placa-de-vídeo-e-drivers)
   - [1.5 Mapear o NAS como unidades M:, P: e B:](#15-mapear-o-nas-como-unidades-m-p-e-b)
   - [1.6 Atualizar o Windows](#16-atualizar-o-windows)
- [2. WSL (Linux dentro do Windows)](#2-wsl-linux-dentro-do-windows)
   - [2.1 Instalar o WSL com Ubuntu](#21-instalar-o-wsl-com-ubuntu)
   - [2.2 Instalar o WSL com Arch](#22-instalar-o-wsl-com-arch)
   - [2.3 Aplicar os configfiles no WSL](#23-aplicar-os-configfiles-no-wsl)
   - [2.4 Atualizar o WSL depois de um merge](#24-atualizar-o-wsl-depois-de-um-merge)
   - [2.5 NAS no WSL](#25-nas-no-wsl)
   - [2.6 Onde rodar cada coisa](#26-onde-rodar-cada-coisa)
- [3. Linux (Ubuntu, Fedora, Arch)](#3-linux-ubuntu-fedora-arch)
   - [3.1 Instalar tudo num Linux novo](#31-instalar-tudo-num-linux-novo)
   - [3.2 Aplicar só os dotfiles (bash, git, vim, tmux)](#32-aplicar-só-os-dotfiles-bash-git-vim-tmux)
   - [3.3 Placa de vídeo e driver](#33-placa-de-vídeo-e-driver)
   - [3.4 NAS no Linux](#34-nas-no-linux)
   - [3.5 Atualizar o Linux](#35-atualizar-o-linux)
- [4. Mac](#4-mac)
   - [4.1 Instalar tudo num Mac novo](#41-instalar-tudo-num-mac-novo)
   - [4.2 Instalar os apps e a parte de música](#42-instalar-os-apps-e-a-parte-de-música)
   - [4.3 Atualizar o Mac](#43-atualizar-o-mac)
- [5. Em qualquer sistema com bash (Mac, Linux, WSL)](#5-em-qualquer-sistema-com-bash-mac-linux-wsl)
   - [5.1 Conferir se está tudo certo](#51-conferir-se-está-tudo-certo)
   - [5.2 Instalar ou refazer só um item](#52-instalar-ou-refazer-só-um-item)
   - [5.3 Configurar esta máquina (e-mail do git, logins)](#53-configurar-esta-máquina-e-mail-do-git-logins)
   - [5.4 Guardar um token ou chave](#54-guardar-um-token-ou-chave)
   - [5.5 Desfazer](#55-desfazer)

**Referência** (consulta): [O que dá pra instalar](#o-que-dá-pra-instalar) · [Usando o instalador](#usando-o-instalador) · [NAS (Portello Labs)](#nas-portello-labs) · [Coisas de cada máquina (fora do repositório)](#coisas-de-cada-máquina-fora-do-repositório) · [Vim](#vim) · [Spacemacs](#spacemacs) · [Prompt](#prompt) · [tmux](#tmux) · [Atalhos do terminal](#atalhos-do-terminal) · [Problemas comuns e CI](#problemas-comuns-e-ci) · [Como o repositório está organizado](#como-o-repositório-está-organizado)

---

## 1. Windows

### 1.1 Instalar tudo num Windows novo

**Onde:** PowerShell

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1
```

Abre o menu (↑↓ movem, **espaço** marca, `c` marca a categoria, **Enter** instala). Os marcados já são o setup completo:
programas, Música, Terminal, Hardware, WSL + Ubuntu e os configfiles dentro do WSL.
Sem PowerShell à mão: baixe o repositório e dê dois cliques em `windows\INSTALAR.cmd`.
Se instalou o WSL agora, **reinicie** e siga [2.3](#23-aplicar-os-configfiles-no-wsl).

### 1.2 Aplicar só o prompt no PowerShell e no cmd

**Onde:** PowerShell

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "Starship.Starship,chrisant996.Clink,DEVCOM.JetBrainsMonoNerdFont,promptwin"
```

Instala Starship, Clink e a fonte; põe tema, arte e Starship no perfil do PowerShell (5.1 e 7), liga o cmd e troca a fonte
do Windows Terminal. Abra uma **janela nova**. Rodar de novo atualiza o tema sem duplicar nada.

### 1.3 Instalar só alguns programas

**Onde:** PowerShell

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Lista
```

O `-Lista` mostra cada item com o código. Depois passe os códigos separados por vírgula:

```powershell
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "AlphaTheta.rekordbox,Soulseek.SoulseekQt"
```

### 1.4 Conferir placa de vídeo e drivers

**Onde:** PowerShell

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "hardware"
```

Mostra a placa de vídeo, a versão e a data do driver (amarelo se tiver mais de 6 meses), abre o app ou a página certa
(NVIDIA, AMD, Intel), confere a placa-mãe e os equipamentos de áudio e lista dispositivos com erro de driver.

### 1.5 Mapear o NAS como unidades M:, P: e B:

**Onde:** PowerShell

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "nas"
```

Pergunta o endereço (`192.168.15.9`, sem `http://`) e o usuário; a senha fica no Gerenciador de Credenciais.

### 1.6 Atualizar o Windows

**Onde:** PowerShell

```powershell
winget upgrade --all
```

Pra pegar itens novos do repositório, rode o [1.1](#11-instalar-tudo-num-windows-novo) de novo: o que já está instalado é pulado.

## 2. WSL (Linux dentro do Windows)

### 2.1 Instalar o WSL com Ubuntu

**Onde:** PowerShell

```powershell
wsl --install -d Ubuntu
```

Reinicie se pedir, abra **Ubuntu** no menu Iniciar e crie usuário e senha (a senha é a do `sudo`). Siga o [2.3](#23-aplicar-os-configfiles-no-wsl).

### 2.2 Instalar o WSL com Arch

**Onde:** PowerShell

```powershell
wsl --install archlinux
```

O Arch abre como **root** e sem `sudo`. **Onde:** no Arch (como root), crie seu usuário (troque `ana`):

```bash
pacman -Syu --needed sudo vim
useradd -m -G wheel ana && passwd ana
echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/wheel
printf '[user]\ndefault=ana\n' >> /etc/wsl.conf
```

**Onde:** PowerShell: `wsl --terminate archlinux`. Abra o Arch de novo (o prompt vira `$`) e siga o [2.3](#23-aplicar-os-configfiles-no-wsl).
Não rode o instalador como root: ele configuraria a pasta do root, não a sua.

### 2.3 Aplicar os configfiles no WSL

**Onde:** terminal do WSL

```bash
sudo apt update && sudo apt install -y git curl        # Ubuntu
sudo pacman -Syu --needed git curl                     # Arch
git clone https://github.com/anabastos/configfiles ~/configfiles
~/configfiles/install.sh
exec bash -l
```

Os itens marcados no menu bastam. A fonte é a do Windows Terminal: o [1.2](#12-aplicar-só-o-prompt-no-powershell-e-no-cmd) já
troca pra JetBrainsMono Nerd Font.

### 2.4 Atualizar o WSL depois de um merge

**Onde:** terminal do WSL

```bash
cd ~/configfiles && git pull && ./install.sh
exec bash -l
./install.sh --doctor
```

Se o `git pull` reclamar de *local changes*: `git status` e `git restore <arquivo>` no que você mexeu na mão.

### 2.5 NAS no WSL

**Onde:** terminal do WSL

```bash
~/configfiles/install.sh --only nas
nas mount && nas status
```

| Pergunta | Resposta |
|---|---|
| Endereço | `192.168.15.9` (sem `http://`) |
| Pastas do NAS | Enter (`sharedmusic projects backup`: são nomes, não caminhos) |
| Montar em | Enter (`~/nas`) |
| Montar ao ligar (fstab)? | **não** no WSL |

Se o NAS já estiver mapeado no Windows ([1.5](#15-mapear-o-nas-como-unidades-m-p-e-b)), ele aparece em `/mnt/m`, `/mnt/p` e `/mnt/b`.

### 2.6 Onde rodar cada coisa

| Pra quê | Onde |
|---|---|
| Vim, Neovim, Spacemacs, git, Claude Code, linguagens | **WSL** (o Emacs abre em janela própria) |
| Ableton, rekordbox, jogos, apps | Windows |
| Arquivos do NAS | Windows (`M:`, `P:`, `B:`) ou WSL (`~/nas`) |

- Projetos **dentro do Linux** (`~/code/...`): em `/mnt/c` ou `~/nas` git e editores ficam lentos.
- Arquivos do WSL pelo Explorador: `\\wsl$\archlinux\home\ana` (ou `\\wsl$\Ubuntu\home\...`).
- `win` vai pra sua pasta do Windows; `code .` abre no VS Code do Windows.
- O git do WSL usa o login do GitHub salvo no Windows: não pede senha no `push`.

## 3. Linux (Ubuntu, Fedora, Arch)

### 3.1 Instalar tudo num Linux novo

**Onde:** terminal

```bash
sudo apt update && sudo apt install -y curl    # Ubuntu / Debian
sudo dnf install -y curl                       # Fedora
sudo pacman -S --needed curl                   # Arch
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

O `bootstrap.sh` instala o git, clona em `~/configfiles` e abre o menu. Depois: `exec bash -l` e escolha a fonte
**JetBrainsMono Nerd Font** no terminal.

### 3.2 Aplicar só os dotfiles (bash, git, vim, tmux)

**Onde:** terminal

```bash
~/configfiles/install.sh --only dotfiles,maquina
exec bash -l
```

Se o seu shell padrão for o **zsh** (caso do Manjaro), o item `dotfiles` liga também o `~/.zshrc` do repositório, com os
mesmos aliases, funções e prompt do bash. Nesse caso use `exec zsh -l`.

### 3.3 Placa de vídeo e driver

**Onde:** terminal

```bash
~/configfiles/install.sh --only hardware
```

NVIDIA: instala o driver oficial (Ubuntu, Fedora, Arch ou Manjaro, pelo `mhwd`) e pede reinício. AMD/Intel: Mesa e Vulkan atualizados. Confere firmware (fwupd).

### 3.4 NAS no Linux

**Onde:** terminal

```bash
~/configfiles/install.sh --only nas
nas mount
```

Mesmas respostas do [2.5](#25-nas-no-wsl); aqui pode responder **sim** ao fstab pra montar ao ligar.

### 3.5 Atualizar o Linux

**Onde:** terminal

```bash
cd ~/configfiles && git pull && ./install.sh
update                     # alias: apt / dnf / pacman, conforme a distro
./install.sh --doctor
```

## 4. Mac

### 4.1 Instalar tudo num Mac novo

**Onde:** Terminal

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

Na primeira vez o macOS pede as *Ferramentas de Linha de Comando do Xcode*: aceite e rode de novo. O Homebrew instala sozinho.
Depois: `exec bash -l` e a fonte **JetBrainsMono Nerd Font** no Terminal/iTerm2.

### 4.2 Instalar os apps e a parte de música

**Onde:** Terminal

```bash
~/configfiles/install.sh --only macapps,musica
```

`macapps` instala tudo do [`setup/Brewfile`](setup/Brewfile); `musica` instala Ableton Live Suite, rekordbox e SoulseekQt.

### 4.3 Atualizar o Mac

**Onde:** Terminal

```bash
cd ~/configfiles && git pull && ./install.sh
brew update && brew upgrade
./install.sh --doctor
```

## 5. Em qualquer sistema com bash (Mac, Linux, WSL)

### 5.1 Conferir se está tudo certo

```bash
~/configfiles/install.sh --doctor
```

Só confere (não muda nada): links, programas, fonte, terminfo do tmux, área de transferência, e-mail do git e tokens soltos.
✦/✓ = certo; ✗ = falta, e a linha diz qual item resolve.

### 5.2 Instalar ou refazer só um item

```bash
~/configfiles/install.sh --list                  # itens deste sistema
~/configfiles/install.sh --only node,python      # só esses
~/configfiles/install.sh --dry-run --only rust   # mostra o que faria
```

### 5.3 Configurar esta máquina (e-mail do git, logins)

```bash
gh auth login              # GitHub
glab auth login            # GitLab, se usar
~/configfiles/install.sh --only maquina
```

Grava só em `~/.gitconfig.local`, `~/.bashrc.local` e `~/.spacemacs.local.el` (fora do repositório).

### 5.4 Guardar um token ou chave

```bash
segredo set ANTHROPIC_API_KEY     # pede o valor sem mostrar
segredo ls
segredo check
```

A chave da API do Claude se cria em [platform.claude.com/settings/keys](https://platform.claude.com/settings/keys) e é cobrada
à parte da assinatura. Só o chat do gptel no Emacs usa; o `claude` e o agent-shell usam o login normal.

### 5.5 Desfazer

Os arquivos que existiam antes dos links estão em `~/.dotfiles-backup/<data>/`. Copie de volta o que quiser.

---

# Referência

## O que dá pra instalar

### Mac / Linux / WSL (`install.sh`)

| Item | O que instala | Padrão |
|---|---|:-:|
| `dotfiles` | liga `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig`, `~/.gitignore_global`, `~/.vimrc`, `~/.spacemacs`, `~/.editorconfig`, `~/.tmux.conf`, `~/.config/nvim/init.vim` e os comandos `nas` e `segredo` ao repositório. Os arquivos antigos vão pra `~/.dotfiles-backup/<data>/` | ✅ |
| `maquina` | pergunta o que é só desta máquina (e-mail do git, login do GitLab pelo `glab`, Docker, tmux abrindo sozinho, Discord no Emacs, tokens) e grava fora do repositório. Pode rodar de novo pra mudar | ✅ |
| `base` | git, git-lfs, curl, vim, neovim, tmux, ripgrep, fzf, jq, tree, htop, gh, glab, diff-so-fancy, bash-completion (+ bash novo no Mac) | ✅ |
| `prompt` | Starship + JetBrainsMono Nerd Font | ✅ |
| `node` | **nvm** + Node LTS + pnpm + bun | ✅ |
| `ai` | Claude Code (instalador oficial) + `claude-agent-acp`, a ponte pro agent-shell do Emacs | ✅ |
| `python` | Python 3 + pipx + **uv** | ✅ |
| `go` | Go (versão oficial mais nova) + gopls e gotags | |
| `rust` | Rust via rustup | ✅ |
| `clojure` | Java (Temurin no Mac, OpenJDK no Linux) + Clojure CLI + Leiningen | ✅ |
| `emacs` | Emacs + Spacemacs + servidores de linguagem (TypeScript, Pyright, YAML, Docker), rust-analyzer, clj-kondo, claude-agent-acp | |
| `macapps` | só Mac: tudo do [`setup/Brewfile`](setup/Brewfile) | ✅ |
| `apps` | só Linux: apps pelo Flatpak (Chrome, VS Code, Discord, Spotify, TIDAL Hi-Fi, OBS, Steam, osu!…) + Docker | ✅ |
| `musica` | só Mac: Ableton Live Suite, rekordbox, SoulseekQt | ✅ |
| `hardware` | detecta a placa de vídeo e instala/confere o driver (Linux: NVIDIA, AMD, Intel; Mac: atualizações do sistema) | ✅ |
| `nas` | monta as pastas do NAS e configura o comando `nas` | |
| `tailscale` | Tailscale (Mac e Linux; no WSL use o do Windows) | |
| `ghostty` | terminal [Ghostty](https://ghostty.org) (pacman no Arch/Manjaro, cask no Mac) com o tema do repositório; a config vem com o item `dotfiles` | ✅ |
| `ratty` | terminal [Ratty](https://github.com/orhun/ratty) (pacman no Arch/Manjaro; nos outros pelo cargo, que precisa do item `rust`) + Nerd Font; a config vem com o item `dotfiles` | |

### Windows (`windows/instalar.ps1`)

| Categoria | Programas |
|---|---|
| Dev | Git, VS Code, Visual Studio 2026 Community, .NET 10 SDK, **nvm-windows + Node LTS**, Bun, Python 3.14, **uv**, Rust (rustup), Java, Google Cloud SDK, Docker Desktop, Postman, Beekeeper Studio, JetBrainsMono Nerd Font, Claude Code, Codex + Copilot (npm) |
| Internet | Claude, Dia, Chrome, Discord, Telegram, Zoom, Thunderbird, Tailscale |
| Trabalho | Notion, Notion Calendar, Microsoft 365 |
| Música | Ableton Live 12 Suite (abre a sua conta), rekordbox, SoulseekQt, driver da M-Track |
| Mídia | TIDAL, Spotify, VLC, OBS, Audacity, LMMS, MuseScore 4, Muse Hub |
| Jogos | Steam, Roblox, Roblox Studio, osu!lazer, League of Legends |
| Utilitários | 7-Zip, WizTree |
| Terminal | **Starship** + **Clink** e o mesmo prompt do WSL no PowerShell e no cmd: tema rosa e verde, arte de arco-íris no PowerShell e a fonte JetBrainsMono Nerd Font no Windows Terminal |
| Sistema | **Hardware** (detecta a placa de vídeo e confere os drivers), WSL + Ubuntu, configfiles dentro do WSL, mapear o NAS (desmarcado por padrão) |

**Item Hardware:** mostra a placa de vídeo, a versão e a data do driver, e avisa se o driver tem mais de 6 meses.
Com placa **NVIDIA** ele abre o NVIDIA app (ou a página pra baixar), com **AMD** abre o Adrenalin (ou a página de drivers
com Auto-Detect), e com **Intel** instala o Intel Driver & Support Assistant. Também mostra a placa-mãe, confere se interfaces
de áudio e controladoras (M-Audio, Pioneer DDJ, Push…) estão com driver e lista qualquer dispositivo com problema de
driver, abrindo o Windows Update nas atualizações opcionais.

O **Dia** ainda não tem pacote no winget: o instalador abre a página oficial de download (precisa do Windows 11).
O **Node LTS avulso** existe no menu, mas vem desmarcado: use ele *ou* o nvm, não os dois.

### Qual programa existe em qual sistema

| Programa | Windows | Mac | Linux |
|---|:-:|:-:|:-:|
| Chrome, VS Code, Discord, Telegram, Zoom, Thunderbird, Spotify, OBS, VLC, Audacity, LMMS, MuseScore, Steam, osu!, Postman, Beekeeper | ✅ | ✅ | ✅ Flatpak |
| Docker | ✅ Desktop | ✅ Desktop | ✅ Engine |
| TIDAL | ✅ | ✅ | ⚠️ TIDAL Hi-Fi (não oficial) |
| SoulseekQt | ✅ | ✅ | ❌ |
| rekordbox | ✅ | ✅ | ❌ |
| Ableton Live | ✅ manual (conta) | ✅ | ❌ |
| Driver M-Track | ✅ manual (site) | não precisa | ❌ |
| Claude, Dia | ✅ | ✅ | ❌ |
| Notion, Office | ✅ | ✅ | ❌ → navegador |
| Roblox, League of Legends | ✅ | ✅ | ❌ |
| Visual Studio, Muse Hub | ✅ | ❌ / ❌ | ❌ |
| Driver de placa de vídeo | ✅ item Hardware | vem com o macOS | ✅ item `hardware` |

---

## Usando o instalador

```sh
~/configfiles/install.sh                     # menu
~/configfiles/install.sh --list              # lista os itens deste sistema
~/configfiles/install.sh --only node,ai      # só esses, sem menu
~/configfiles/install.sh --all               # tudo que existe pra este sistema
~/configfiles/install.sh --dry-run           # mostra o que faria, sem fazer nada
~/configfiles/install.sh --doctor            # confere links, programas, fonte, área de transferência e segredos
~/configfiles/install.sh -y --only base      # aceita as perguntas com a resposta padrão
```

No menu: **↑↓** (ou `j`/`k`) mexem o seletor rosa, **espaço** marca ★ / desmarca ☆, os números `1`–`9` vão direto no item, `a` marca tudo, `n` desmarca tudo, **Enter** instala, `q` sai.

No final ele mostra um resumo do que não deu certo. Resolva e rode de novo: o que já foi instalado é pulado.

---

## NAS (Portello Labs)

Pastas compartilhadas do NAS: `sharedmusic`, `projects` e `backup`.

**Mac / Linux / WSL:** marque o item `nas`. Ele pergunta o endereço (IP da rede, nome na rede ou nome no Tailscale),
o usuário e onde montar (padrão `~/nas`). Depois:

```sh
nas mount            # monta tudo em ~/nas/<pasta>
nas mount projects   # só uma
nas status
nas open             # abre no Finder / Explorer / gerenciador de arquivos
nas umount
```

| Sistema | Onde fica a senha |
|---|---|
| Mac | Chaves (Keychain). O primeiro `nas mount` pergunta e oferece salvar |
| Linux / WSL | `~/.config/nas/credentials`, só você lê (permissão 600). Dá pra montar sozinho ao ligar (o instalador oferece adicionar no `/etc/fstab`) |
| Windows | Gerenciador de Credenciais. As pastas viram as unidades `M:` (música), `P:` (projetos) e `B:` (backup) |

Na pergunta **"Pastas do NAS"** vão só os **nomes** das pastas lá no NAS (`sharedmusic projects backup`), não um caminho.
**"Montar em"** é a pasta deste computador onde o NAS aparece (`~/nas`). O instalador recusa caminhos como `\\wsl$\...`.

**No WSL:** responda **não** ao `/etc/fstab` e use `nas mount` quando precisar (se o NAS estiver desligado, o WSL demora
pra abrir). Se o NAS já estiver mapeado no Windows (`M:`, `P:`, `B:`), ele também aparece no WSL em `/mnt/m`, `/mnt/p`,
`/mnt/b`, sem precisar do `nas mount`.

**Fora de casa:** instale o Tailscale (item `tailscale`, ou o do Windows) e use o nome do NAS no Tailscale como endereço.

---

## Coisas de cada máquina (fora do repositório)

| Arquivo | Pra quê |
|---|---|
| `~/.secrets` | tokens e senhas, com permissão 600. Use o comando `segredo`, não edite na mão. Carregado pelo bashrc |
| `~/.bashrc.local` | ajustes só daquela máquina (`DOCKER_HOST`, tmux abrindo sozinho…) |
| `~/.gitconfig.local` | e-mail do git desta máquina, login do GitLab pelo glab, assinatura GPG, pager |
| `~/.spacemacs.local.el` | Emacs só desta máquina, ex.: `(setq ana/elcord t)` liga o Discord |
| `~/.tmux.local.conf` | tmux só desta máquina |
| `~/.config/nas/` | config e senha do NAS |

O item **`maquina`** do instalador preenche esses arquivos com perguntas (rode de novo quando quiser mudar).
Ele escreve só dentro de um bloco marcado `configfiles:maquina`; o resto do arquivo é seu.

**Tokens e senhas: comando `segredo`**

```sh
segredo set ANTHROPIC_API_KEY   # pergunta o valor sem mostrar e salva em ~/.secrets
segredo ls                      # lista só os nomes
segredo get GITLAB_TOKEN        # pra usar em script: $(segredo get GITLAB_TOKEN)
segredo rm NOME
segredo check                   # permissão 600 e procura token esquecido no gitconfig/bashrc.local/repo
```

Nunca coloque token no `~/.gitconfig` (nem em `url … insteadOf`): use `gh auth login` / `glab auth login` e rode o item
`maquina`, que liga o git a esses logins no `~/.gitconfig.local`. Não rode `gh auth setup-git` nem `git config --global`:
o `~/.gitconfig` é link pro repositório, e eles escreveriam lá dentro. Use `git config -f ~/.gitconfig.local …`.

Exemplo de `~/.gitconfig.local` com assinatura:

```ini
[user]
	signingkey = SUA_CHAVE_GPG
[commit]
	gpgsign = true
[core]
	pager = diff-so-fancy | less --tabs=4 -RFX
```

---

## Vim

- Os plugins (via vim-plug) se instalam sozinhos na primeira vez. Pra atualizar: `:PlugUpdate`.
- Lint, formatação ao salvar e LSP pelo **ALE** (ex.: `'gd` vai pra definição, `'gR` renomeia; o *localleader* é `'`).
- `Ctrl-P` busca arquivos, `Ctrl-F` busca texto (ripgrep). `Espaço 2` abre o NERDTree, `Espaço 1` o Tagbar.
- `H` / `L` vão pro começo / fim da linha. `Espaço c` copia pra área de transferência, `Espaço v` cola.
- Snippets próprios ficam em [`vim/snippets/`](vim/snippets).
- O **Neovim** usa a mesma config e os mesmos plugins (`~/.config/nvim/init.vim` só carrega o `~/.vimrc`).
- O **WakaTime** só carrega se o `~/.wakatime.cfg` tiver uma `api_key` (ou com `WAKATIME_API_KEY`); sem chave, nada aparece.

## Spacemacs

- Layers: JS/TS, Python, Rust, Clojure, Elixir, Haskell, OCaml, ReasonML, Elm, Docker, Kubernetes, org, git…
- **agent-shell** pra usar o Claude Code dentro do Emacs:
  `M-x agent-shell-anthropic-start-claude-code`.
- **elcord** mostra no Discord o que você está editando.
- Fonte Victor Mono (com Fira Code de reserva). No WSL a fonte do Emacs tem que estar **dentro do Linux** (o Emacs do WSL
  não enxerga as fontes do Windows); sem ela ele usa a padrão.
- **Chave da API do Claude** (só pro chat do gptel no Emacs): crie em [platform.claude.com/settings/keys](https://platform.claude.com/settings/keys)
  (*Create key*) e guarde com `segredo set ANTHROPIC_API_KEY`. A API é cobrada à parte da assinatura do Claude.
  O agent-shell e o `claude` no terminal usam o login normal da sua conta, sem chave.

## Prompt

O bashrc usa o **Starship** com o tema de [`prompt/starship.toml`](prompt) e mostra a arte de `prompt/art.txt`
ao abrir o terminal. Se algum dos dois não existir, ele só pula.
A arte sai com um arco-íris que corre e faíscas piscando por meio segundo e para colorida (`prompt/art.sh`;
`ART_FRAMES=0` no `~/.bashrc.local` desliga a animação). Só aparece no primeiro terminal: nem em painel do tmux nem
em shell aberto dentro de outro.
No fim do prompt fica um `λ`: verde se o último comando deu certo, rosa se falhou.

## tmux

`~/.tmux.conf` usa `TERM=tmux-256color` dentro do tmux (nunca o nome do terminal de fora, tipo `ratty`), liga
truecolor, mouse, Esc sem atraso pro vim e painéis novos na mesma pasta. `prefixo h/j/k/l` anda entre painéis (o
`Ctrl-h/j/k/l` sem prefixo fica pro bash: apagar, limpar a tela, apagar até o fim). `prefixo r` recarrega a config.

Copiar e colar no Ratty com tmux: selecione com o mouse, que o tmux copia pra área de transferência do sistema
(precisa de `wl-copy` ou `xclip`, que o item `base` instala); cole com `Ctrl+Shift+V` ou `Ctrl+Alt+V`.

Em notebook híbrido com o driver `nouveau`, o `bin/ratty` abre o Ratty na placa integrada (na NVIDIA ele fecha sozinho).

Quem abre o tmux é o **Ratty** (`[shell]` no `terminal/ratty.toml`): toda janela do Ratty entra na sessão `default`, e
os outros terminais (editor, ssh) ficam com um bash normal. Pra abrir o tmux sozinho em qualquer terminal, ponha
`export AUTO_TMUX=1` no `~/.bashrc.local` (o item `maquina` pergunta).

---

## Atalhos do terminal

| Comando | O que faz |
|---|---|
| `..`, `...`, `....` | sobe 1, 2, 3 pastas |
| `l`, `ll`, `la`, `lsd` | listagens (todas, longa, com ocultos, só pastas) |
| `gs`, `gp`, `gst`, `gsta` | git status / push / stash / stash apply |
| `mkd pasta` | cria a pasta e entra nela |
| `o` / `o arquivo` | abre a pasta atual / o arquivo no app padrão |
| `c` | copia a entrada pra área de transferência (`echo oi \| c`) |
| `server [porta]` | servidor HTTP na pasta atual |
| `targz pasta` | cria um `.tar.gz` com a melhor compressão disponível |
| `tre` | árvore de arquivos sem `.git` e `node_modules` |
| `gdiff a b` | diff colorido do git entre dois arquivos |
| `myip` / `localip` | IP público / da rede |
| `path` | mostra o PATH uma pasta por linha |
| `reload` | recarrega o shell |
| `win`, `windown` | (WSL) vai pra sua pasta do Windows / Downloads |
| `update` | atualiza o sistema (brew / apt / dnf / pacman) |

Atalhos do git: `git l` (log em grafo), `git s` (status curto), `git go branch` (troca ou cria), `git dm` (apaga
branches já mergeadas, nunca a main/master), `git amend`, `git reb 3` (rebase dos últimos 3), `git fc texto` (acha commit pelo código), `git mr 123` / `git pr 45`
(baixa um MR do GitLab ou PR do GitHub numa branch local).

---

## Problemas comuns e CI

**Conferir uma máquina:** `./install.sh --doctor` lista o que falta (links, programas, Nerd Font, terminfo do tmux,
wl-copy/xclip, e-mail do git, tokens soltos) sem mudar nada.

**CI:** cada push e PR roda `.github/workflows/check.yml`: sintaxe e shellcheck dos scripts, TOML do Starship e do
Ratty, o tmux.conf carregando, procura de token no repo, o instalador em `--dry-run --all` em Ubuntu, Fedora, Arch e
macOS, os links de verdade num Linux limpo abrindo um shell sem erro e, num Windows de verdade, a sintaxe do
`instalar.ps1` no PowerShell 5.1 e 7, o `-Lista` e o bloco do perfil mostrando a arte.

**Atualizar tudo:**
```sh
cd ~/configfiles && git pull && ./install.sh   # Mac, Linux e WSL; depois: exec bash -l e ./install.sh --doctor
```

No Windows, rode de novo o `instalar.ps1` (o que já está instalado é pulado). Só o prompt do PowerShell/cmd: o comando
com `-Somente` de [Windows + WSL](#windows--wsl).

**Desfazer os links:** os arquivos antigos estão em `~/.dotfiles-backup/<data>/`. Copie de volta o que quiser.

**Problemas comuns**

| Sintoma | Solução |
|---|---|
| Ícones viram quadradinhos | escolha a fonte *JetBrainsMono Nerd Font* no terminal |
| `setlocale: cannot change locale` | normal no Ubuntu novo; o bashrc já cai pro `C.UTF-8` |
| Commit falha com erro de GPG | a assinatura está ligada no `~/.gitconfig.local` mas falta a chave; desligue ou configure o GPG |
| `nas mount` não monta | o NAS está ligado? Você está na mesma rede ou no Tailscale? Teste com `ping <endereço>` |
| Windows: `winget não encontrado` | atualize o *Instalador de Aplicativo* pela Microsoft Store |
| Windows: WSL pede reinício | reinicie, abra o Ubuntu uma vez e rode o instalador de novo |
| Item falhou no meio | rode de novo: o que já foi instalado é pulado. O motivo de cada app do Flatpak fica em `~/.cache/configfiles-install.log` |
| Arch no WSL abre como `root` | normal na primeira vez: crie seu usuário ([Arch no WSL](#arch-no-wsl)) |
| `git pull` reclama de *local changes* | rode `git status`; pra descartar um arquivo mexido na mão: `git restore <arquivo>` |
| PowerShell: "execução de scripts foi desabilitada" | rode o item do prompt de novo, ou `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Arte e prompt não aparecem no PowerShell | abra uma janela **nova**; confira se o Starship instalou (`starship --version`) |

---

## Como o repositório está organizado

```
bootstrap.sh        primeiro passo numa máquina nova (instala git, clona e abre o menu)
install.sh          instalador com menu (Mac/Linux/WSL)
bash/
  bashrc            detecta o sistema e carrega o resto na ordem certa
  bash_profile      shells de login só repassam pro bashrc
  exports           variáveis e PATH (cada ferramenta só entra se estiver instalada)
  aliases           aliases comuns
  functions         funções comuns
  welcome           arte de boas-vindas (bash e zsh)
  os/macos.sh       só no Mac
  os/linux.sh       só no Linux
  os/wsl.sh         extras do WSL por cima do Linux
zsh/zshrc           zsh do Linux (Manjaro): reaproveita os arquivos de bash/
git/
  gitconfig         config comum; inclui ~/.gitconfig.local no fim
  gitignore_global  ignorados em todos os repositórios
vim/
  vimrc             config do vim (vim-plug)
  snippets/         snippets próprios
vim/init.vim        Neovim usando a mesma config do vim
editors/            spacemacs, editorconfig
tmux/tmux.conf      config do tmux
terminal/ghostty    config do terminal Ghostty (mesma fonte e cores)
terminal/ratty.toml config do terminal Ratty (fonte Nerd Font e cores do tema)
prompt/             tema do Starship e arte de boas-vindas
bin/nas             comando que monta as pastas do NAS
bin/ratty           abre o Ratty na placa de vídeo certa
bin/segredo         guarda tokens e senhas em ~/.secrets
setup/Brewfile      pacotes e apps do Mac
windows/            instalador do Windows (INSTALAR.cmd + instalar.ps1)
docs/index.html     guia interativo
```
