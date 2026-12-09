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
git/
  gitconfig         config comum; inclui ~/.gitconfig.local no fim
  gitignore_global  ignorados em todos os repositórios
vim/vimrc
editors/          spacemacs, editorconfig, jsbeautifyrc
setup/            listas de pacotes por sistema
```

## Instalar

```sh
git clone https://github.com/anabastos/configfiles ~/configfiles
cd ~/configfiles
ln -sf "$PWD/bash/bashrc"          ~/.bashrc
ln -sf "$PWD/bash/bash_profile"    ~/.bash_profile
ln -sf "$PWD/git/gitconfig"        ~/.gitconfig
ln -sf "$PWD/git/gitignore_global" ~/.gitignore_global
ln -sf "$PWD/vim/vimrc"            ~/.vimrc
```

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
