# configfiles

Meus dotfiles (bash, git, vim, Spacemacs, Starship) e instaladores pra deixar uma máquina pronta do zero.
Funciona em **macOS**, **Linux** (Ubuntu/Debian, Fedora e Arch) e **Windows** (programas pelo winget + terminal no WSL).

> 📖 **Guia interativo:** abra [`docs/index.html`](docs/index.html) no navegador. Você escolhe o sistema,
> marca o que quer instalar e ele monta os comandos pra copiar.

---

## Sumário

- [Instalação rápida](#instalação-rápida)
  - [macOS](#macos) · [Ubuntu / Debian](#ubuntu--debian) · [Fedora](#fedora) · [Arch](#arch) · [Windows + WSL](#windows--wsl)
- [O que dá pra instalar](#o-que-dá-pra-instalar)
- [Usando o instalador](#usando-o-instalador)
- [Depois de instalar](#depois-de-instalar)
- [NAS (Portello Labs)](#nas-portello-labs)
- [Coisas de cada máquina (fora do repositório)](#coisas-de-cada-máquina-fora-do-repositório)
- [Vim](#vim) · [Spacemacs](#spacemacs) · [Prompt](#prompt)
- [Atalhos do terminal](#atalhos-do-terminal)
- [Atualizar, desfazer e problemas comuns](#atualizar-desfazer-e-problemas-comuns)
- [Como o repositório está organizado](#como-o-repositório-está-organizado)

---

## Instalação rápida

Todos os instaladores **podem rodar de novo quantas vezes quiser**: o que já estiver instalado é pulado.

### macOS

1. Abra o **Terminal**.
2. Rode:
   ```sh
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
   ```
   Se for a primeira vez, o macOS pede pra instalar as *Ferramentas de Linha de Comando do Xcode*. Aceite e rode o comando de novo.
3. Marque o que quer no menu e aperte **Enter**. O Homebrew é instalado sozinho se faltar.
4. Pra ter os apps (Chrome, Dia, Claude, VS Code, TIDAL, Spotify…), marque também o item **`macapps`**.
5. Feche e abra o Terminal. No iTerm2/Terminal, escolha a fonte **JetBrainsMono Nerd Font**.

### Ubuntu / Debian

```sh
sudo apt update && sudo apt install -y curl
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

Testado no Ubuntu 24.04. O que não existir no apt da sua versão (ex.: `fastfetch`) é só avisado e pulado.

### Fedora

```sh
sudo dnf install -y curl
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

### Arch

```sh
sudo pacman -S --needed curl
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
```

### Windows + WSL

**1. Programas do Windows.** Abra o **PowerShell** e rode:

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1
```

Ou baixe o repositório e dê dois cliques em `windows\INSTALAR.cmd`.

O menu separa por categoria (Dev, Internet, Trabalho, Mídia, Jogos, Utilitários, Sistema): **↑↓** movem, **espaço** marca,
`c` marca/desmarca a categoria inteira, `a` todos, `n` nenhum, **Enter** instala.

**Só o prompt bonito no PowerShell e no cmd** (sem instalar o resto): no PowerShell, rode

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "Starship.Starship,chrisant996.Clink,DEVCOM.JetBrainsMonoNerdFont,promptwin"
```

Isso instala o Starship, o Clink e a fonte, coloca o tema do repositório em `~/.config/starship.toml`, põe a arte e o
Starship no perfil do PowerShell (5.1 e 7), liga o Starship no cmd e troca a fonte do Windows Terminal. Depois, abra uma
janela nova do PowerShell ou do cmd. Pra atualizar o tema quando ele mudar no repositório, rode o mesmo comando de novo:
o que já está instalado é pulado e o bloco do perfil é trocado, não duplicado.

**2. Reinicie** se o WSL tiver acabado de ser instalado. Depois abra **Ubuntu** no menu Iniciar e crie seu usuário.

**3. Terminal (dentro do WSL).** Rode o instalador do Windows de novo, só com o item *Configfiles no WSL*,
ou abra o Ubuntu e rode o comando do [Ubuntu](#ubuntu--debian).

**4. Fonte.** No Windows Terminal: *Configurações → Ubuntu → Aparência → Tipo de fonte → JetBrainsMono Nerd Font*.

---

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
| `ratty` | terminal [Ratty](https://github.com/orhun/ratty) pelo cargo (precisa do item `rust`) + Nerd Font; a config vem com o item `dotfiles` | |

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

## Depois de instalar

- Abra um terminal novo (ou `exec bash -l`).
- **Git:** edite `~/.gitconfig.local` pra ligar a assinatura de commits (veja [abaixo](#coisas-de-cada-máquina-fora-do-repositório)).
- **Vim:** na primeira vez que abrir, os plugins são baixados sozinhos.
- **Spacemacs:** na primeira vez que abrir o Emacs, ele baixa os pacotes (demora uns minutos). Depois rode `SPC f e v` pra validar o `.spacemacs`.
- **Claude Code:** rode `claude` e faça login.
- **GitHub CLI:** `gh auth login`.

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

## Spacemacs

- Layers: JS/TS, Python, Rust, Clojure, Elixir, Haskell, OCaml, ReasonML, Elm, Docker, Kubernetes, org, git…
- **agent-shell** pra usar o Claude Code dentro do Emacs:
  `M-x agent-shell-anthropic-start-claude-code`.
- **elcord** mostra no Discord o que você está editando.
- Fonte Victor Mono (com Fira Code de reserva).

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

## Atualizar, desfazer e problemas comuns

**Conferir uma máquina:** `./install.sh --doctor` lista o que falta (links, programas, Nerd Font, terminfo do tmux,
wl-copy/xclip, e-mail do git, tokens soltos) sem mudar nada.

**CI:** cada push e PR roda `.github/workflows/check.yml`: sintaxe e shellcheck dos scripts, TOML do Starship e do
Ratty, o tmux.conf carregando, procura de token no repo, o instalador em `--dry-run --all` em Ubuntu, Fedora, Arch e
macOS, e os links de verdade num Linux limpo abrindo um shell sem erro.

**Atualizar tudo:**
```sh
cd ~/configfiles && git pull && ./install.sh
```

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
| Item falhou no meio | rode de novo: o que já foi instalado é pulado |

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
  os/macos.sh       só no Mac
  os/linux.sh       só no Linux
  os/wsl.sh         extras do WSL por cima do Linux
git/
  gitconfig         config comum; inclui ~/.gitconfig.local no fim
  gitignore_global  ignorados em todos os repositórios
vim/
  vimrc             config do vim (vim-plug)
  snippets/         snippets próprios
vim/init.vim        Neovim usando a mesma config do vim
editors/            spacemacs, editorconfig
tmux/tmux.conf      config do tmux
terminal/ratty.toml config do terminal Ratty (fonte Nerd Font e cores do tema)
prompt/             tema do Starship e arte de boas-vindas
bin/nas             comando que monta as pastas do NAS
bin/segredo         guarda tokens e senhas em ~/.secrets
setup/Brewfile      pacotes e apps do Mac
windows/            instalador do Windows (INSTALAR.cmd + instalar.ps1)
docs/index.html     guia interativo
```
