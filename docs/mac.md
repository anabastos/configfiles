# Mac

Tudo que dá pra fazer no macOS com o `install.sh` e o Homebrew. Volta pro [README](../readme.md).

## Índice

- [1. Instalar tudo num Mac novo](#1-instalar-tudo-num-mac-novo)
- [2. Apps e música](#2-apps-e-música)
- [3. Conferir sistema e drivers](#3-conferir-sistema-e-drivers)
- [4. NAS](#4-nas)
- [5. Atualizar](#5-atualizar)
- [6. Comandos do dia a dia](#6-comandos-do-dia-a-dia)
- [7. Tudo que instala no Mac](#7-tudo-que-instala-no-mac)
- [8. Arquivos ligados ao repositório](#8-arquivos-ligados-ao-repositório)

## 1. Instalar tudo num Mac novo

**Onde:** Terminal (Aplicativos → Utilitários → Terminal)

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

Baixa e roda o `bootstrap.sh`: na primeira vez o macOS pede as *Ferramentas de Linha de Comando do Xcode* (aceite e rode
de novo); depois ele clona em `~/configfiles` e abre o menu. O Homebrew é instalado sozinho se faltar.
Depois: `exec bash -l` e a fonte **JetBrainsMono Nerd Font** no Terminal/iTerm2.

## 2. Apps e música

```bash
~/configfiles/install.sh --only macapps,musica
```

| Item | O que faz |
|---|---|
| `macapps` | `brew bundle --file setup/Brewfile`: instala tudo do Brewfile (lista abaixo); o que já existe é pulado |
| `musica` | Ableton Live Suite, rekordbox e SoulseekQt (casks). A licença do Ableton vem do login na sua conta |

M-Track e controladoras Pioneer DDJ não precisam de driver no Mac.

## 3. Conferir sistema e drivers

```bash
~/configfiles/install.sh --only hardware
```

No Mac os drivers vêm com o sistema: ele mostra a placa de vídeo e lista atualizações pendentes do macOS
(instale com `sudo softwareupdate -ia`).

## 4. NAS

```bash
~/configfiles/install.sh --only nas
nas mount
```

A senha fica no **Chaves (Keychain)**: o primeiro `nas mount` pergunta e oferece salvar. As pastas aparecem em
`/Volumes/<pasta>` e em `~/nas/<pasta>`.

## 5. Atualizar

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

Pros apps: `brew update && brew upgrade`.

## 6. Comandos do dia a dia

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

## 7. Tudo que instala no Mac

Cada item do menu do `install.sh`, o que ele instala e **como** (no Mac):

| Item | Padrão | O que instala | Como |
|---|:-:|---|---|
| `dotfiles` | ✅ | links do repositório no seu home (tabela abaixo) e cria `~/.gitconfig.local` | `ln -s`; o que existia vai pra `~/.dotfiles-backup/<data>/` |
| `maquina` | ✅ | e-mail do git desta máquina, login do gh/glab no git, Docker/tmux/Discord no Emacs, segredos | perguntas; grava em `~/.gitconfig.local`, `~/.bashrc.local`, `~/.spacemacs.local.el` |
| `base` | ✅ | ferramentas de terminal (lista por gerenciador abaixo) | Homebrew |
| `prompt` | ✅ | Starship + JetBrainsMono Nerd Font | `brew install starship` + cask da fonte |
| `node` | ✅ | nvm + Node LTS + pnpm + bun | script oficial do nvm (sem mexer no bashrc), `nvm install --lts`, `npm i -g pnpm bun` |
| `ai` | ✅ | Claude Code + ponte ACP pro Emacs | `curl -fsSL https://claude.ai/install.sh \| bash` + `npm i -g @agentclientprotocol/claude-agent-acp` |
| `python` | ✅ | Python 3, pipx, uv | Homebrew |
| `rust` | ✅ | rustup + toolchain estável | `curl https://sh.rustup.rs \| sh -s -- -y --no-modify-path` |
| `clojure` | ✅ | Java, Clojure CLI, Leiningen, rlwrap | cask temurin + `clojure/tools/clojure` + leiningen |
| `go` | | Go mais novo + gopls e gotags | Homebrew + `go install` |
| `emacs` | | Emacs + Spacemacs + servidores de linguagem (typescript@6, typescript-language-server, pyright, yaml-language-server, dockerfile-language-server-nodejs, prettier), rust-analyzer, clj-kondo | `emacs-plus` (tap d12frosted); `git clone` do Spacemacs em `~/.emacs.d`; `npm i -g` |
| `macapps` | ✅ | todos os apps do `setup/Brewfile` (lista abaixo) | `brew bundle` |
| `musica` | ✅ | Ableton Live Suite, rekordbox, SoulseekQt | casks do Homebrew |
| `hardware` | ✅ | nada pra instalar: mostra a placa e se tem atualização do macOS | `system_profiler` + `softwareupdate -l` |
| `nas` | | comando `nas`; a senha fica no Keychain | `mount volume` do macOS |
| `tailscale` | | Tailscale | cask `tailscale-app` |
| `ghostty` | ✅ | terminal Ghostty | cask `ghostty` |
| `ratty` | | terminal Ratty | `cargo install --locked ratty` |

**Item `base` por gerenciador:**

| Gerenciador | Pacotes |
|---|---|
| Homebrew | bash bash-completion@2 coreutils git git-lfs gh glab gnupg pinentry-mac vim neovim tmux tree htop ripgrep fzf jq wget diff-so-fancy fastfetch pigz zstd (e oferece o bash novo como shell padrão) |

**Brewfile (item `macapps`)**, gerado a partir do `setup/Brewfile` ("(app)" = cask):

- **Taps:** `d12frosted/emacs-plus`
- **Shell e terminal:** `bash`, `bash-completion@2`, `coreutils`, `findutils`, `gnu-sed`, `moreutils`, `fastfetch`, `tree`, `htop`, `ripgrep`, `fzf`, `jq`, `wget`, `nmap`, `diff-so-fancy`
- **Git e GitHub:** `git`, `git-lfs`, `gh`, `gnupg`, `pinentry-mac`, `openssh`
- **Compressão:** `gzip`, `pigz`, `pbzip2`, `zstd`
- **Editores:** `neovim`, `vim`, `emacs-plus`, `ispell`, `cmake`, `libvterm`, `fontconfig`
- **Linguagens:** `python`, `pipx`, `uv`, `oven-sh/bun/bun`, `go`, `clojure/tools/clojure`, `leiningen`, `elixir`, `erlang`, `cabal-install`, `opam`, `ruby-build`, `rbenv`
- **Nuvem e DevOps:** `awscli`, `gcloud-cli` (app), `circleci`
- **Apps:** `temurin` (app), `dotnet-sdk` (app), `docker-desktop` (app), `claude` (app), `claude-code` (app), `thebrowsercompany-dia` (app), `google-chrome` (app), `iterm2` (app), `visual-studio-code` (app), `slack` (app), `telegram-desktop` (app), `discord` (app), `tidal` (app), `spotify` (app), `vlc` (app), `obs` (app), `streamlabs` (app), `audacity` (app), `musescore` (app), `insomnia` (app), `postman` (app), `beekeeper-studio` (app), `notion` (app), `notion-calendar` (app), `microsoft-office` (app), `zoom` (app), `thunderbird` (app), `keepassxc` (app), `gimp` (app), `transmission` (app), `stremio` (app), `pomello` (app), `flux-app` (app), `league-of-legends` (app), `steam` (app), `osu` (app), `roblox` (app), `robloxstudio` (app), `tailscale-app` (app)
- **Música e DJ (o item "musica" do install.sh também instala estes):** `ableton-live-suite` (app), `rekordbox` (app), `soulseek` (app)
- **Fontes:** `font-hack` (app), `font-source-code-pro` (app), `font-victor-mono` (app), `font-jetbrains-mono-nerd-font` (app)

## 8. Arquivos ligados ao repositório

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
