# configfiles

Meus dotfiles de bash, git e vim. Funcionam no **macOS**, no **Linux** e no **Windows via WSL**.

## Como está organizado

```
bash/
  bashrc          carrega tudo na ordem certa e detecta o sistema
  bash_profile    shells de login só repassam pro bashrc
  exports         variáveis e PATH (cada ferramenta só entra se estiver instalada)
  aliases         aliases comuns
  functions       funções comuns
  os/macos.sh     só no Mac (pbcopy, osascript, Spotlight…)
  os/linux.sh     só no Linux (xdg-open, xclip, apt/dnf/pacman…)
  os/wsl.sh       extras do WSL por cima do Linux (clip.exe, wslview, `win`)
prompt/           tema do Starship e arte de boas-vindas
git/
  gitconfig         config comum; inclui ~/.gitconfig.local no fim
  gitignore_global  ignorados em todos os repositórios
vim/vimrc
editors/          spacemacs, editorconfig, jsbeautifyrc
setup/            Brewfile do Mac
bin/nas           monta as pastas do NAS
install.sh        instalador com menu (Mac/Linux/WSL)
windows/          instalador do Windows (winget + WSL + NAS)
```

## Instalar

### Mac, Linux ou WSL

```sh
git clone https://github.com/anabastos/configfiles ~/configfiles
~/configfiles/install.sh
```

Abre um menu pra marcar o que instalar:

| item | o que faz |
|---|---|
| `dotfiles` | liga `~/.bashrc`, `~/.gitconfig`, `~/.vimrc` etc. ao repositório (backup dos antigos em `~/.dotfiles-backup/`) |
| `base` | git, vim, neovim, ripgrep, fzf, jq, tree, htop, gh, diff-so-fancy… |
| `prompt` | Starship + JetBrainsMono Nerd Font |
| `node` | nvm + Node LTS + pnpm + bun |
| `ai` | Claude Code (instalador oficial) + Codex e Copilot CLI |
| `python` / `go` / `rust` / `clojure` | linguagens (Clojure inclui Java e Leiningen) |
| `emacs` | Emacs + Spacemacs |
| `macapps` | só no Mac: apps do `setup/Brewfile` |
| `nas` | monta as pastas do NAS e instala o comando `nas` |
| `tailscale` | Tailscale (no WSL use o do Windows) |

Sem menu: `./install.sh --only dotfiles,node` · `./install.sh --all` · `./install.sh --dry-run` mostra o que faria.

### Windows

Dê dois cliques em `windows/INSTALAR.cmd`. Ele mostra um menu com os programas (via winget), WSL + Ubuntu,
os configfiles dentro do WSL e o mapeamento do NAS como unidades (`M:` música, `P:` projetos, `B:` backup).

### NAS

Depois do item `nas`:

```sh
nas mount      # monta sharedmusic, projects e backup em ~/nas
nas status
nas umount
```

A config fica em `~/.config/nas/` (fora do repositório). No Linux/WSL a senha fica em
`~/.config/nas/credentials` com permissão 600; no Mac, no Keychain; no Windows, no Gerenciador de Credenciais.

## Coisas de cada máquina (fora do repositório)

- `~/.secrets`: tokens e senhas em `export`
- `~/.bashrc.local`: ajustes só daquela máquina
- `~/.gitconfig.local`: assinatura GPG, pager etc. Exemplo:

```ini
[user]
	signingkey = SUA_CHAVE
[commit]
	gpgsign = true
[core]
	pager = diff-so-fancy | less --tabs=4 -RFX
```
