#!/usr/bin/env bash
# Instalador dos configfiles: macOS, Linux e WSL.
#
#   ./install.sh                  menu pra escolher o que instalar
#   ./install.sh --all            instala tudo que existe pra este sistema
#   ./install.sh --only node,ai   instala só esses itens
#   ./install.sh --list           mostra os itens
#   ./install.sh --dry-run        mostra o que faria, sem fazer nada
#   ./install.sh --doctor         confere links, programas, fonte e segredos (não muda nada)
#
# Pode rodar de novo quantas vezes quiser: o que já existe é pulado.

set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
USER="${USER:-$(id -un)}"
YES=0

# O que um item instala o seguinte já enxerga (rustup, uv, lein…), sem abrir outro terminal
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Versões fixadas (atualize aqui)
NVM_VERSION="v0.40.6"

# ---------- saída (cores do tema Starship: rosa, verde neon, turquesa) ----------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
	if [[ ${COLORTERM:-} == *truecolor* || ${COLORTERM:-} == *24bit* || ${TERM_PROGRAM:-} =~ ^(iTerm.app|vscode|WezTerm)$ || -n ${WT_SESSION:-} ]]; then
		fg() { printf '\e[38;2;%s;%s;%sm' "$1" "$2" "$3"; }; bg() { printf '\e[48;2;%s;%s;%sm' "$1" "$2" "$3"; }
	else # terminal com 256 cores: usa o tom mais próximo
		fg() { printf '\e[38;5;%sm' "$4"; }; bg() { printf '\e[48;5;%sm' "$4"; }
	fi
	B=$'\e[1m'; DIM=$'\e[2m'; R=$'\e[0m'
	PINK=$(fg 205 75 135 169);  NEON=$(fg 57 255 20 46);   TEAL=$(fg 64 196 200 44)
	LILAC=$(fg 190 170 255 147); YLW=$(fg 255 214 102 221); GREY=$(fg 135 140 160 103)
	RED=$(fg 255 95 87 203);    BLK=$(fg 0 0 0 16);         WHT=$(fg 232 232 238 255)
	BGNEON=$(bg 57 255 20 46);  BGPATH=$(bg 66 72 93 60);   BGTEAL=$(bg 6 150 154 30); BGSEL=$(bg 45 47 62 236)
	CUR_HIDE=$'\e[?25l'; CUR_SHOW=$'\e[?25h'
else
	B=''; DIM=''; R=''; PINK=''; NEON=''; TEAL=''; LILAC=''; YLW=''; GREY=''; RED=''; BLK=''; WHT=''
	BGNEON=''; BGPATH=''; BGTEAL=''; BGSEL=''; CUR_HIDE=''; CUR_SHOW=''
fi
GRN="$NEON"; CYN="$PINK"
step() { printf '\n  %s★%s %s%s%s %s⋆✮%s\n' "$PINK" "$R" "$PINK$B" "$*" "$R" "$YLW" "$R"; }
ok()   { printf '    %s✦%s %s\n' "$NEON" "$R" "$*"; }
warn() { printf '    %s✧ %s%s\n' "$YLW" "$*" "$R"; }
err()  { printf '    %s✗ %s%s\n' "$RED" "$*" "$R" >&2; }
FALHAS=()
LOG="$HOME/.cache/configfiles-install.log" # saída completa do que roda sem mostrar na tela
falhou() { err "$1"; FALHAS+=("$1"); }

# run comando args...  → executa (ou só mostra no --dry-run)
run() {
	if [ "$DRY" = 1 ]; then printf '    %s$%s %s%s%s\n' "$PINK" "$R" "$GREY" "$*" "$R"; return 0; fi
	"$@"
}
# run_sh 'pipeline | com | pipes'
run_sh() {
	if [ "$DRY" = 1 ]; then printf '    %s$%s %s%s%s\n' "$PINK" "$R" "$GREY" "$1" "$R"; return 0; fi
	bash -c "set -o pipefail; $1"
}
has() { command -v "$1" >/dev/null 2>&1; }

ask_yn() { # ask_yn "pergunta" padrão(s/n)
	local def="${2:-n}" ans
	if [ "$YES" = 1 ]; then [ "$def" = s ]; return; fi
	read -r -p "  $1 [$([ "$def" = s ] && echo S/n || echo s/N)] " ans
	ans="${ans:-$def}"
	[[ $ans =~ ^[sSyY] ]]
}

# ---------- sistema ----------
case "$(uname -s)" in
	Darwin) OS=macos ;;
	Linux)  if grep -qi microsoft /proc/version 2>/dev/null; then OS=wsl; else OS=linux; fi ;;
	*) err "Sistema não suportado: $(uname -s). No Windows, use windows/INSTALAR.cmd"; exit 1 ;;
esac

PM=""
if [ "$OS" = macos ]; then PM=brew
elif has apt-get; then PM=apt
elif has dnf; then PM=dnf
elif has pacman; then PM=pacman
fi

load_brew() {
	for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
		[ -x "$b" ] && eval "$("$b" shellenv)" && return 0
	done
	return 1
}

ensure_brew() {
	has brew || load_brew || {
		step "Instalando Homebrew"
		run_sh '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
		[ "$DRY" = 1 ] || load_brew
	}
}

pkg_installed() { # o pacote já está instalado?
	case "$PM" in
		brew) brew list --versions "${1##*/}" >/dev/null 2>&1 || brew list --cask --versions "${1##*/}" >/dev/null 2>&1 ;;
		apt) grep -q "install ok installed" <<<"$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" ;;
		dnf) rpm -q "$1" >/dev/null 2>&1 ;;
		pacman) pacman -Qi "$1" >/dev/null 2>&1 ;;
		*) return 1 ;;
	esac
}

APT_UPDATED=0
PACMAN_UPDATED=0
# Rolling release: instalar com a lista velha dá 404 ou mistura versões; atualiza tudo uma vez
pacman_atualiza() {
	[ "$PACMAN_UPDATED" = 1 ] && return 0
	PACMAN_UPDATED=1
	ok "atualizando o sistema antes de instalar (pacman -Syu)"
	run sudo pacman -Syu --noconfirm || warn "não consegui atualizar o sistema; tentando instalar assim mesmo"
}
pkg_install() { # instala só o que falta; os que não existirem na distro só geram aviso
	[ $# -eq 0 ] && return 0
	[ "$PM" = brew ] && ensure_brew
	local falta=() ja=() p
	for p in "$@"; do
		if pkg_installed "$p"; then ja+=("${p##*/}"); else falta+=("$p"); fi
	done
	[ ${#ja[@]} -gt 0 ] && ok "já instalados: ${ja[*]}"
	[ ${#falta[@]} -eq 0 ] && return 0
	set -- "${falta[@]}"
	case "$PM" in
		brew) run brew install "$@" || falhou "brew: $*" ;;
		apt)
			if [ "$APT_UPDATED" = 0 ]; then run sudo apt-get update -qq; APT_UPDATED=1; fi
			if ! run sudo apt-get install -y -qq "$@" 2>/dev/null; then
				local p; for p in "$@"; do
					run sudo apt-get install -y -qq "$p" >/dev/null 2>&1 || warn "apt: '$p' não existe nesta versão, pulando"
				done
			fi ;;
		dnf) run sudo dnf install -y --skip-unavailable "$@" || falhou "dnf: $*" ;;
		pacman)
			pacman_atualiza
			run sudo pacman -S --needed --noconfirm "$@" || falhou "pacman: $*" ;;
		*) falhou "Não achei gerenciador de pacotes (brew/apt/dnf/pacman)" ;;
	esac
}

npm_install() { # npm install -g só dos pacotes que faltam
	local falta=() p
	for p in "$@"; do
		if [ "$DRY" = 0 ] && npm ls -g --depth=0 "$p" >/dev/null 2>&1; then ok "já instalado: $p"; else falta+=("$p"); fi
	done
	[ ${#falta[@]} -eq 0 ] && return 0
	run npm install -g "${falta[@]}"
}

load_nvm() {
	export NVM_DIR="$HOME/.nvm"
	if [ -s "$NVM_DIR/nvm.sh" ]; then source "$NVM_DIR/nvm.sh"; return 0; fi
	if has brew && [ -s "$(brew --prefix)/opt/nvm/nvm.sh" ]; then source "$(brew --prefix)/opt/nvm/nvm.sh"; return 0; fi
	return 1
}

# ================= ITENS =================
# id|descrição|sistemas|marcado por padrão|categoria
ITENS=(
	"dotfiles|Dotfiles: liga bashrc, gitconfig, vimrc, tmux etc. (faz backup dos atuais)|macos linux wsl|1|terminal"
	"base|Ferramentas de terminal: git, curl, vim, neovim, ripgrep, fzf, jq, tree, htop…|macos linux wsl|1|terminal"
	"prompt|Prompt Starship + fonte JetBrainsMono Nerd Font (ícones do tema)|macos linux wsl|1|terminal"
	"maquina|Esta máquina: e-mail do git, glab, Docker, tmux, Discord e segredos (fora do repo)|macos linux wsl|1|terminal"
	"node|Node.js LTS via nvm ${NVM_VERSION} + pnpm + bun|macos linux wsl|1|linguagens"
	"ai|Claude Code (instalador oficial) + ponte ACP pro Emacs|macos linux wsl|1|linguagens"
	"python|Python 3 + pipx + uv|macos linux wsl|1|linguagens"
	"go|Go (última versão oficial)|macos linux wsl|0|linguagens"
	"rust|Rust via rustup|macos linux wsl|1|linguagens"
	"clojure|Java (Temurin/OpenJDK) + Clojure CLI + Leiningen|macos linux wsl|1|linguagens"
	"emacs|Emacs + Spacemacs|macos linux wsl|0|editores"
	"macapps|Apps do Mac pelo Brewfile (Claude, Dia, Chrome, VS Code, Discord, Steam, Notion…)|macos|1|apps"
	"apps|Apps pelo Flatpak (Chrome, VS Code, Discord, Spotify, OBS, Steam…) + Docker|linux|1|apps"
	"musica|Música e DJ: Ableton Live Suite, rekordbox e SoulseekQt|macos|1|música"
	"hardware|Detecta a placa de vídeo e instala/confere o driver|macos linux wsl|1|sistema"
	"nas|NAS de casa (Portello Labs): monta as pastas compartilhadas + comando \`nas\`|macos linux wsl|0|casa"
	"tailscale|Tailscale (acesso ao NAS fora de casa)|macos linux|0|casa"
	"ghostty|Terminal Ghostty (rápido e leve, com o tema do repositório)|macos linux|1|terminal"
	"ratty|Terminal Ratty (GPU; pacman no Arch, cargo nos outros) + JetBrainsMono Nerd Font|macos linux|0|terminal"
)
item_field() { local IFS='|' campos; read -r -a campos <<<"$1"; echo "${campos[$2]}"; }
item_ok_here() { [[ " $(item_field "$1" 2) " == *" $OS "* ]]; }

# ================= INSTALAÇÕES =================

# Arquivos do repositório → onde eles aparecem no home (item dotfiles e --doctor)
LINKS=(
	"bash/bashrc|$HOME/.bashrc"
	"bash/bash_profile|$HOME/.bash_profile"
	"git/gitconfig|$HOME/.gitconfig"
	"git/gitignore_global|$HOME/.gitignore_global"
	"vim/vimrc|$HOME/.vimrc"
	"vim/init.vim|$HOME/.config/nvim/init.vim"
	"editors/editorconfig|$HOME/.editorconfig"
	"tmux/tmux.conf|$HOME/.tmux.conf"
	"terminal/ghostty|$HOME/.config/ghostty/config"
	"terminal/ratty.toml|$HOME/.config/ratty/ratty.toml"
	"editors/spacemacs|$HOME/.spacemacs"
	"bin/nas|$HOME/.local/bin/nas"
	"bin/segredo|$HOME/.local/bin/segredo"
)
# zsh como shell padrão no Linux (ex.: Manjaro): liga também o zshrc
if [ "$OS" != macos ] && [ "$(basename "${SHELL:-}")" = zsh ]; then LINKS+=("zsh/zshrc|$HOME/.zshrc"); fi

do_dotfiles() {
	step "Dotfiles"
	local backup
	backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
	link() { # link origem destino
		local src="$DOTFILES/$1" dst="$2"
		if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then ok "$dst já aponta pro repositório"; return; fi
		if [ -e "$dst" ] || [ -L "$dst" ]; then
			run mkdir -p "$backup"
			run mv "$dst" "$backup/"
			warn "$dst antigo foi pra $backup"
		fi
		run mkdir -p "$(dirname "$dst")"
		run ln -s "$src" "$dst" && ok "$dst → $1"
	}
	local l
	for l in "${LINKS[@]}"; do link "${l%%|*}" "${l#*|}"; done

	# Config local do git (fora do repositório)
	if [ ! -f "$HOME/.gitconfig.local" ]; then
		if [ "$DRY" = 1 ]; then
			printf '%s  (criaria ~/.gitconfig.local)%s\n' "$DIM" "$R"
		else
			{
				echo "; Config do git só desta máquina (não vai pro repositório)"
				# No WSL, usa o login do GitHub que já está salvo no Windows
				local gcm="/mnt/c/Program Files/Git/mingw64/bin/git-credential-manager.exe"
				if [ "$OS" = wsl ] && [ -x "$gcm" ]; then
					printf '[credential]\n\thelper = "%s"\n' "$gcm"
				fi
				echo "; Pra assinar commits com GPG, descomente e coloque sua chave:"
				echo ";[user]"
				echo ";	signingkey = SUA_CHAVE"
				echo ";[commit]"
				echo ";	gpgsign = true"
			} > "$HOME/.gitconfig.local"
			ok "criado ~/.gitconfig.local (edite pra ligar a assinatura GPG)"
		fi
	fi
}

# Liga o diff-so-fancy no git desta máquina, sem trocar um pager já escolhido
git_pager() {
	local gl="$HOME/.gitconfig.local"
	[ "$DRY" = 0 ] && has diff-so-fancy || return 0
	git config -f "$gl" core.pager >/dev/null 2>&1 && return 0
	git config -f "$gl" core.pager 'diff-so-fancy | less --tabs=4 -RFX'
	git config -f "$gl" interactive.diffFilter 'diff-so-fancy --patch'
	ok "git usa o diff-so-fancy"
}

do_base() {
	step "Ferramentas de terminal"
	case "$PM" in
		brew)
			pkg_install bash bash-completion@2 coreutils git git-lfs gh glab gnupg pinentry-mac \
				vim neovim tmux tree htop ripgrep fzf jq wget diff-so-fancy fastfetch pigz zstd
			# bash novo como shell padrão (o do macOS é o 3.2, de 2007)
			local nb; nb="$(brew --prefix 2>/dev/null)/bin/bash"
			if [ "$DRY" = 0 ] && [ -x "$nb" ] && [ "$SHELL" != "$nb" ] && ask_yn "Usar o bash novo ($nb) como shell padrão?" s; then
				grep -qx "$nb" /etc/shells || echo "$nb" | sudo tee -a /etc/shells >/dev/null
				chsh -s "$nb" && ok "shell padrão: $nb"
			fi ;;
		apt)
			pkg_install git git-lfs curl wget ca-certificates gnupg unzip zip build-essential \
				vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy gh glab bind9-dnsutils \
				wl-clipboard xclip
			# diff-so-fancy não está no apt do Ubuntu 24.04: vai pelo npm se tiver Node
			if ! has diff-so-fancy; then
				load_nvm 2>/dev/null || true
				if has npm; then npm_install diff-so-fancy; else warn "diff-so-fancy fica pra depois (precisa do Node; rode de novo com o item node)"; fi
			fi ;;
		dnf)
			pkg_install git git-lfs curl wget gnupg2 unzip zip gcc make \
				vim-enhanced neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch gh glab bind-utils \
				wl-clipboard xclip ;;
		pacman)
			pkg_install git git-lfs curl wget gnupg unzip zip base-devel \
				vim neovim tmux tree htop ripgrep fzf jq bash-completion pigz zstd fastfetch diff-so-fancy github-cli glab bind wl-clipboard xclip ;;
	esac
	git_pager
}

do_prompt() {
	step "Starship"
	if has starship; then
		ok "starship já instalado"
	elif [ "$PM" = brew ] || [ "$PM" = pacman ]; then
		pkg_install starship
	else
		# -y: sem perguntas; instala em /usr/local/bin
		run_sh 'curl -fsSL https://starship.rs/install.sh | sh -s -- -y' || falhou "Starship"
	fi

	step "Nerd Font (JetBrainsMono)"
	case "$OS" in
		macos) ensure_brew; run brew install --cask font-jetbrains-mono-nerd-font || falhou "Nerd Font" ;;
		wsl) ok "no WSL a fonte é a do Windows Terminal: o windows/INSTALAR.cmd instala e você escolhe ela em Configurações → Perfil → Aparência" ;;
		linux)
			if [ "$PM" = pacman ]; then pkg_install ttf-jetbrains-mono-nerd; return; fi
			local fdir="$HOME/.local/share/fonts/JetBrainsMonoNerd"
			if [ -d "$fdir" ]; then ok "fonte já instalada"; return; fi
			run mkdir -p "$fdir"
			run_sh "curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz | tar -xJ -C '$fdir' && fc-cache -f '$fdir'" \
				&& ok "fonte instalada; escolha 'JetBrainsMono Nerd Font' no seu terminal" || falhou "Nerd Font" ;;
	esac
}

do_node() {
	step "Node.js (nvm ${NVM_VERSION})"
	if ! load_nvm; then
		# PROFILE=/dev/null: não deixa o instalador mexer no ~/.bashrc (o nosso já carrega o nvm)
		run_sh "curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh | PROFILE=/dev/null bash" \
			|| { falhou "nvm"; return; }
		[ "$DRY" = 1 ] || load_nvm
	else
		ok "nvm já instalado"
	fi
	if [ "$DRY" = 1 ]; then
		run nvm install --lts; run nvm alias default 'lts/*'; npm_install pnpm bun
		return
	fi
	if [ "$(nvm version 'lts/*' 2>/dev/null)" != "N/A" ] && [ -n "$(nvm version 'lts/*' 2>/dev/null)" ]; then
		ok "Node LTS já instalado ($(nvm version 'lts/*'))"
	else
		nvm install --lts --latest-npm || falhou "Node LTS"
	fi
	nvm alias default 'lts/*' >/dev/null

	# corepack não vem mais com o Node 25+, então pnpm e bun vão pelo npm
	npm_install pnpm bun || falhou "pnpm/bun"
	# O npm 12 bloqueia o postinstall, e sem ele o bun não abre: libera só esses dois
	local p
	for p in pnpm bun; do
		"$p" --version >/dev/null 2>&1 && continue
		npm install -g --allow-scripts=pnpm,bun "$p" && "$p" --version >/dev/null 2>&1 || falhou "$p instalado, mas não abre"
	done
	ok "node $(node -v 2>/dev/null)"
}

do_ai() {
	step "Claude Code"
	if has claude; then
		ok "já instalado (ele se atualiza sozinho)"
	else
		# Instalador oficial: não precisa de Node e se atualiza sozinho; vai pra ~/.local/bin
		run_sh 'curl -fsSL https://claude.ai/install.sh | bash' || falhou "Claude Code"
	fi

	step "Ponte ACP (Claude Code dentro do Emacs, pelo agent-shell)"
	[ "$DRY" = 1 ] || load_nvm || true
	if [ "$DRY" = 0 ] && ! has npm; then
		warn "precisa do Node pra ponte ACP (marque o item node); o Claude Code no terminal já funciona"; return
	fi
	npm_install @agentclientprotocol/claude-agent-acp || falhou "claude-agent-acp"
}

# Escreve um bloco gerenciado (entre marcadores) num arquivo, trocando o anterior.
# put_block arquivo "conteúdo" [prefixo de comentário]
put_block() {
	local f="$1" body="$2" c="${3:-#}" tmp
	local ini="$c >>> configfiles:maquina (gerado pelo install.sh; edite rodando o item maquina)" fim="$c <<< configfiles:maquina"
	touch "$f"
	tmp="$(mktemp)"
	awk -v b="$c >>> configfiles:maquina" -v e="$fim" 'index($0,b)==1{skip=1;next} index($0,e)==1{skip=0;next} !skip' "$f" >"$tmp"
	[ -n "$body" ] && printf '%s\n%s\n%s\n' "$ini" "$body" "$fim" >>"$tmp"
	mv "$tmp" "$f"
}

# Pergunta um texto; com -y fica com o padrão
ask_text() { # ask_text "pergunta" padrão → ecoa a resposta
	local ans
	if [ "$YES" = 1 ]; then echo "$2"; return; fi
	read -r -p "  $1 [$2]: " ans
	echo "${ans:-$2}"
}

do_maquina() {
	step "Esta máquina (fica fora do repositório)"
	if [ "$DRY" = 1 ]; then
		printf '%s  (perguntaria e-mail do git, glab, Docker, tmux, Discord no Emacs e segredos; escreveria ~/.gitconfig.local, ~/.bashrc.local, ~/.spacemacs.local.el e ~/.secrets)%s\n' "$DIM" "$R"
		return
	fi
	local gl="$HOME/.gitconfig.local" v

	# Git: identidade desta máquina (ex.: e-mail do trabalho) sobrescreve a do repositório
	# Com -y não dá pra perguntar: só mantém o que já estiver no .gitconfig.local
	# (nunca copia pra cá a identidade do repositório).
	if [ "$YES" = 1 ]; then
		v="$(git config -f "$gl" user.email || true)"
		if [ -n "$v" ]; then ok "git: $v (do ~/.gitconfig.local)"; else warn "git: sem e-mail próprio desta máquina; rode o item maquina sem -y pra definir"; fi
	else
		v="$(ask_text "Nome no git nesta máquina" "$(git config -f "$gl" user.name || git config user.name || echo "")")"
		[ -n "$v" ] && git config -f "$gl" user.name "$v"
		v="$(ask_text "E-mail no git nesta máquina" "$(git config -f "$gl" user.email || git config user.email || echo "")")"
		[ -n "$v" ] && git config -f "$gl" user.email "$v" && ok "git: $v"
	fi

	# GitLab: o glab guarda o login e entrega pro git (nada de token no gitconfig)
	if has glab; then
		git config -f "$gl" --unset-all credential.https://gitlab.com.helper 2>/dev/null || true
		git config -f "$gl" --add credential.https://gitlab.com.helper ''
		git config -f "$gl" --add credential.https://gitlab.com.helper '!glab auth git-credential'
		ok "git usa o login do glab no gitlab.com (se precisar: glab auth login)"
	fi

	# GitHub: mesma ideia com o gh. Vai pro .gitconfig.local porque o ~/.gitconfig
	# é link pro repositório (um `gh auth setup-git` escreveria dentro dele).
	if has gh; then
		local h
		for h in https://github.com https://gist.github.com; do
			git config -f "$gl" --unset-all "credential.$h.helper" 2>/dev/null || true
			git config -f "$gl" --add "credential.$h.helper" ''
			git config -f "$gl" --add "credential.$h.helper" "!$(command -v gh) auth git-credential"
		done
		ok "git usa o login do gh no github.com (se precisar: gh auth login)"
	fi

	# Logins que faltam. GIT_CONFIG_GLOBAL: se eles mexerem no git, é no arquivo local, não no do repositório
	if [ "$YES" = 0 ]; then
		if has gh && ! gh auth status >/dev/null 2>&1 && ask_yn "Entrar no GitHub agora (abre o navegador)?" s; then
			GIT_CONFIG_GLOBAL="$gl" gh auth login --hostname github.com --git-protocol https --web || warn "login do GitHub não terminou; depois: gh auth login"
		fi
		if has glab && ! glab auth status --hostname gitlab.com >/dev/null 2>&1 && ask_yn "Entrar no GitLab agora?" n; then
			GIT_CONFIG_GLOBAL="$gl" glab auth login --hostname gitlab.com || warn "login do GitLab não terminou; depois: glab auth login"
		fi
	fi

	# Com -y, os arquivos locais ficam como estão (responder "não" a tudo apagaria
	# o que você já tinha escolhido)
	if [ "$YES" = 1 ]; then
		ok "~/.bashrc.local e ~/.spacemacs.local.el mantidos (rode sem -y pra mudar)"
		return
	fi

	# ~/.bashrc.local
	local body=""
	if [ -S /var/run/docker.sock ] && ask_yn "Forçar o Docker do sistema (DOCKER_HOST=unix:///var/run/docker.sock; útil se sobrou o podman-docker)?" n; then
		body+=$'export DOCKER_HOST=unix:///var/run/docker.sock\n'
	fi
	if has tmux && ask_yn "Abrir o tmux sozinho em QUALQUER terminal novo? (o Ratty já abre o tmux pela config dele; isso é pra outros terminais)" n; then
		body+=$'export AUTO_TMUX=1\n'
	fi
	put_block "$HOME/.bashrc.local" "${body%$'\n'}"
	ok "~/.bashrc.local atualizado"

	# ~/.spacemacs.local.el
	local el="(setq ana/elcord nil)"
	ask_yn "Mostrar no Discord o que você edita no Emacs (elcord)?" n && el="(setq ana/elcord t)"
	put_block "$HOME/.spacemacs.local.el" "$el" ";;"
	ok "~/.spacemacs.local.el: $el"

	# Segredos: nunca no repositório, sempre no ~/.secrets via `segredo`
	local seg="$DOTFILES/bin/segredo" s
	for s in ANTHROPIC_API_KEY GITLAB_TOKEN; do
		if grep -qx "$s" <<<"$("$seg" ls)"; then ok "segredo $s já salvo"
		elif ask_yn "Salvar $s agora (fica só em ~/.secrets)?" n; then "$seg" set "$s"; fi
	done
	ok "mais segredos depois: segredo set NOME · segredo ls · segredo check"
}

do_python() {
	step "Python"
	case "$PM" in
		brew) pkg_install python pipx uv ;;
		apt) pkg_install python3 python3-pip python3-venv pipx ;;
		dnf) pkg_install python3 python3-pip pipx ;;
		pacman) pkg_install python python-pip python-pipx ;;
	esac
	if has uv; then
		ok "uv já instalado ($(uv --version 2>/dev/null))"
	elif [ "$PM" != brew ]; then
		# UV_NO_MODIFY_PATH: o ~/.local/bin já está no PATH pelo nosso exports
		run_sh 'curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh' || falhou "uv"
	fi
}

go_tools() { # ferramentas que o vim-go usa
	[ "$DRY" = 1 ] && { run go install golang.org/x/tools/gopls@latest github.com/jstemmer/gotags@latest; return; }
	export PATH="/usr/local/go/bin:$HOME/go/bin:$PATH"
	has go || return 0
	go install golang.org/x/tools/gopls@latest && go install github.com/jstemmer/gotags@latest || falhou "gopls/gotags"
}

do_go() {
	step "Go"
	# Homebrew e Arch/Manjaro já têm o Go atual; duas versões só confundiriam o PATH
	if [ "$PM" = brew ] || [ "$PM" = pacman ]; then pkg_install go; go_tools; return; fi
	# Os pacotes das outras distros costumam estar velhos; pega a versão oficial
	local ver arch
	if [ "$DRY" = 1 ]; then run_sh "baixaria a última versão de https://go.dev/dl/ pra /usr/local/go"; return; fi
	ver="$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)" || { falhou "Go: não consegui ver a versão"; return; }
	case "$(uname -m)" in x86_64) arch=amd64 ;; aarch64|arm64) arch=arm64 ;; *) falhou "Go: arquitetura $(uname -m)"; return ;; esac
	if has go && [ "$(go env GOVERSION 2>/dev/null)" = "$ver" ]; then ok "$ver já instalado"; go_tools; return; fi
	run_sh "curl -fsSL https://go.dev/dl/${ver}.linux-${arch}.tar.gz -o /tmp/go.tgz && sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf /tmp/go.tgz && rm /tmp/go.tgz" \
		&& ok "$ver em /usr/local/go" || falhou "Go"
	go_tools
}

do_rust() {
	step "Rust"
	if has rustup || [ -x "$HOME/.cargo/bin/rustup" ]; then ok "rustup já instalado; atualizando"; run "${HOME}/.cargo/bin/rustup" update || falhou "rustup update"; return; fi
	# --no-modify-path: o ~/.cargo/bin já está no PATH pelo nosso exports
	run_sh "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path" || { falhou "Rust"; return; }
	[ "$DRY" = 1 ] || [ -x "$HOME/.cargo/bin/rustup" ] || falhou "Rust (rustup não ficou em ~/.cargo/bin)"
}

do_clojure() {
	step "Java + Clojure"
	case "$PM" in
		brew)
			ensure_brew
			if pkg_installed temurin || has java; then ok "Java já instalado"; else run brew install --cask temurin || falhou "Temurin"; fi
			pkg_install clojure/tools/clojure leiningen rlwrap ;;
		*)
			case "$PM" in
				apt) pkg_install default-jdk rlwrap ;;
				dnf) pkg_install java-latest-openjdk-devel rlwrap ;;
				pacman)
					pkg_install jdk-openjdk rlwrap
					has clojure || pkg_install clojure
					has lein || pkg_install leiningen
					return ;;
			esac
			if ! has clojure; then
				run_sh 'curl -fsSL https://github.com/clojure/brew-install/releases/latest/download/linux-install.sh -o /tmp/clj-install.sh && sudo bash /tmp/clj-install.sh && rm /tmp/clj-install.sh' || falhou "Clojure CLI"
			fi
			if ! has lein; then
				run mkdir -p "$HOME/.local/bin"
				run_sh "curl -fsSL https://codeberg.org/leiningen/leiningen/raw/branch/stable/bin/lein -o '$HOME/.local/bin/lein' && chmod +x '$HOME/.local/bin/lein'" || falhou "Leiningen"
			fi ;;
	esac
}

# Arch/Manjaro: Emacs com janela. O emacs-nox é só de terminal (sem fontes nem ícones do .spacemacs)
emacs_pacman() {
	local pk=emacs
	[ "${XDG_SESSION_TYPE:-}" = wayland ] && pk=emacs-wayland
	if pacman -Qq emacs-nox >/dev/null 2>&1 && [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
		pacman_atualiza
		# --ask 4: aceita trocar o pacote em conflito (com --noconfirm a resposta seria "não")
		run sudo pacman -S --noconfirm --ask 4 "$pk" || falhou "trocar o emacs-nox pelo $pk"
	elif ! pkg_installed emacs; then pkg_install "$pk"
	fi
	pkg_install ttf-fira-code
}

# Baixa os pacotes do Spacemacs já na instalação, em vez de na primeira abertura do Emacs
emacs_pacotes() {
	[ -f "$HOME/.spacemacs" ] && [ -f "$HOME/.emacs.d/init.el" ] || { warn "sem ~/.spacemacs (item dotfiles): os pacotes baixam quando abrir o Emacs"; return 0; }
	if [ "$DRY" = 1 ]; then run emacs --batch -l "$HOME/.emacs.d/init.el"; return 0; fi
	# Só conta Emacs aberto por alguém, não os processos de compilação (--batch) que ele deixa rodando
	if grep -v -e '--batch' <<<"$(pgrep -u "$(id -u)" -a -x emacs)" | grep -c . >/dev/null; then warn "o Emacs está aberto: os pacotes que faltarem baixam na próxima abertura"; return 0; fi
	local log="$HOME/.cache/configfiles-emacs.log" dir d f falta=()
	mkdir -p "$HOME/.cache"
	ok "baixando os pacotes do Spacemacs (na primeira vez leva uns 20 minutos ou mais; log em $log)"
	emacs --batch -l "$HOME/.emacs.d/init.el" >"$log" 2>&1 </dev/null || { falhou "pacotes do Spacemacs (veja $log)"; return 0; }

	# O agent-shell compila errado junto com o cond-let ("Invalid binding"): refaz num Emacs limpo
	dir="$(printf '%s\n' "$HOME"/.emacs.d/elpa/*/develop | sort -V | tail -1)"
	local L=()
	for d in "$dir"/acp-[0-9]* "$dir"/shell-maker-[0-9]* "$dir"/agent-shell-[0-9]*; do
		[ -d "$d" ] || continue
		L+=(-L "$d")
		for f in "$d"/*.el; do
			case "$f" in *-pkg.el | *-autoloads.el) ;; *) [ -f "${f}c" ] || falta+=("$f") ;; esac
		done
	done
	if [ ${#falta[@]} -gt 0 ]; then
		emacs -Q --batch "${L[@]}" -f batch-byte-compile "${falta[@]}" >>"$log" 2>&1 || { falhou "compilar o agent-shell (veja $log)"; return 0; }
	fi
	ok "pacotes do Spacemacs prontos"
}

do_emacs() {
	step "Emacs + Spacemacs"
	case "$PM" in
		brew) ensure_brew; run brew tap d12frosted/emacs-plus; pkg_install emacs-plus ;;
		apt) pkg_install emacs ;;
		dnf) pkg_install emacs ;;
		pacman) emacs_pacman ;;
	esac
	# Servidores de linguagem e ferramentas que o .spacemacs usa
	[ "$DRY" = 1 ] || load_nvm || true
	if [ "$DRY" = 1 ] || has npm; then
		# typescript@6: o 7 não traz mais o tsserver, que o typescript-language-server usa
		npm_install typescript@6 typescript-language-server pyright yaml-language-server \
			dockerfile-language-server-nodejs prettier @agentclientprotocol/claude-agent-acp \
			|| falhou "servidores de linguagem (npm)"
	else
		warn "sem Node: marque o item node pra instalar os servidores de linguagem do Spacemacs"
	fi
	if has rustup; then run rustup component add rust-analyzer; fi
	if ! has clj-kondo; then
		case "$PM" in
			brew) pkg_install borkdude/brew/clj-kondo ;;
			*) run_sh 'curl -fsSL https://raw.githubusercontent.com/clj-kondo/clj-kondo/master/script/install-clj-kondo -o /tmp/install-clj-kondo && sudo bash /tmp/install-clj-kondo && rm /tmp/install-clj-kondo' || falhou "clj-kondo" ;;
		esac
	fi

	if [ -d "$HOME/.emacs.d/.git" ]; then
		run git -C "$HOME/.emacs.d" pull --ff-only && ok "Spacemacs atualizado"
	elif [ -e "$HOME/.emacs.d" ]; then
		warn "$HOME/.emacs.d já existe e não é o Spacemacs; não mexi"
	else
		run git clone --depth 1 https://github.com/syl20bnr/spacemacs "$HOME/.emacs.d" || falhou "Spacemacs"
	fi
	emacs_pacotes
}

# ---------- Flatpak (Linux) ----------
FLATPAK_PRONTO=0
flatpak_setup() {
	[ "$FLATPAK_PRONTO" = 1 ] && return 0
	has flatpak || pkg_install flatpak
	run sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || { falhou "Flathub"; return 1; }
	FLATPAK_PRONTO=1
}
# App já instalado pela distro (pacman/AUR, apt, dnf)? Então não repete no Flatpak.
app_nativo() {
	case "$1" in
		com.google.Chrome) has google-chrome-stable ;;
		com.brave.Browser) has brave ;;
		org.kde.ksudoku) has ksudoku ;;
		com.visualstudio.code) has code ;;
		com.discordapp.Discord) has discord ;;
		org.telegram.desktop) has telegram-desktop || has Telegram ;;
		com.slack.Slack) has slack ;;
		us.zoom.Zoom) has zoom ;;
		org.mozilla.thunderbird_esr) has thunderbird ;;
		com.spotify.Client) has spotify ;;
		com.obsproject.Studio) has obs ;;
		org.videolan.VLC) has vlc ;;
		org.audacityteam.Audacity) has audacity ;;
		com.valvesoftware.Steam) has steam ;;
		org.keepassxc.KeePassXC) has keepassxc ;;
		org.gimp.GIMP) has gimp ;;
		*) return 1 ;;
	esac
}
flatpak_install() { # flatpak_install id "Nome" …
	flatpak_setup || return
	local falta=() nomes=() ja=()
	while [ $# -ge 2 ]; do
		if app_nativo "$1" || { [ "$DRY" = 0 ] && flatpak info "$1" >/dev/null 2>&1; }; then ja+=("$2"); else falta+=("$1"); nomes+=("$2"); fi
		shift 2
	done
	[ ${#ja[@]} -gt 0 ] && ok "já instalados: ${ja[*]}"
	[ ${#falta[@]} -eq 0 ] && return 0
	if [ "$DRY" = 1 ]; then run sudo flatpak install -y --noninteractive flathub "${falta[@]}"; return 0; fi
	# Um por vez: num comando só, a falha de um cancela todos os que vêm depois
	local n total=${#falta[@]} ini motivo t
	mkdir -p "$(dirname "$LOG")"
	ok "instalando $total apps, um por vez (detalhes em $LOG)"
	for n in "${!falta[@]}"; do
		printf '    %s⋯%s %s (%s/%s)\n' "$GREY" "$R" "${nomes[$n]}" "$((n + 1))" "$total"
		for t in 1 2; do # a segunda vez cobre queda de rede
			ini=$(($(wc -l 2>/dev/null <"$LOG" || echo 0) + 1))
			printf '\n== %s flatpak %s (tentativa %s)\n' "$(date '+%F %T')" "${falta[$n]}" "$t" >>"$LOG"
			# XDG_DATA_DIRS: sem ele o update-mime-database, que o flatpak chama como root, avisa à toa que a pasta não está no caminho
			# shellcheck disable=SC2024 # o log é do usuário mesmo; só o flatpak precisa de sudo
			if sudo env XDG_DATA_DIRS=/var/lib/flatpak/exports/share:/usr/local/share:/usr/share timeout 1800 flatpak install -y --noninteractive flathub "${falta[$n]}" >>"$LOG" 2>&1 </dev/null; then
				ok "${nomes[$n]}"; continue 2
			fi
			[ "$t" = 1 ] && warn "${nomes[$n]} falhou; tentando de novo"
		done
		# O motivo é a última linha de erro (ou a última linha) que o flatpak escreveu
		motivo="$(tail -n "+$ini" "$LOG" | grep -iE '^(error|erro)|warning:|aviso:|failed|falh' | tail -1)"
		[ -n "$motivo" ] || motivo="$(tail -n "+$ini" "$LOG" | grep . | tail -1)"
		falhou "${nomes[$n]}: ${motivo:-sem mensagem do flatpak} (log: $LOG)"
	done
}

do_apps() {
	step "Apps (Flatpak)"
	flatpak_install \
		com.google.Chrome "Chrome" com.visualstudio.code "VS Code" \
		com.discordapp.Discord "Discord" org.telegram.desktop "Telegram" com.slack.Slack "Slack" \
		us.zoom.Zoom "Zoom" org.mozilla.thunderbird_esr "Thunderbird" \
		com.spotify.Client "Spotify" com.mastermindzh.tidal-hifi "TIDAL Hi-Fi (não oficial)" \
		com.obsproject.Studio "OBS" org.videolan.VLC "VLC" org.audacityteam.Audacity "Audacity" \
		io.lmms.LMMS "LMMS" org.musescore.MuseScore "MuseScore" \
		com.valvesoftware.Steam "Steam" sh.ppy.osu "osu!lazer" com.stremio.Stremio "Stremio" \
		com.getpostman.Postman "Postman" io.beekeeperstudio.Studio "Beekeeper Studio" rest.insomnia.Insomnia "Insomnia" \
		org.keepassxc.KeePassXC "KeePassXC" org.gimp.GIMP "GIMP" com.transmissionbt.Transmission "Transmission" \
		com.brave.Browser "Brave" com.yubico.yubioath "Yubico Authenticator" org.kde.ksudoku "KSudoku"

	step "Docker"
	if has docker; then ok "já instalado"
	else
		case "$PM" in
			apt) pkg_install docker.io docker-compose-v2 ;;
			dnf) pkg_install moby-engine docker-compose ;;
			pacman) pkg_install docker docker-compose ;;
		esac
		run sudo systemctl enable --now docker 2>/dev/null || true
	fi
	if [ "$DRY" = 0 ] && ! grep -qw docker <<<"$(id -nG)"; then run sudo usermod -aG docker "$USER" && ok "você entrou no grupo docker (vale a partir do próximo login)"; fi

	warn "sem versão pra Linux: Claude (app), Dia, Notion e Office (use no navegador), Roblox, Visual Studio, League of Legends e Muse Hub"
}

do_musica() {
	step "Música e DJ"
	case "$OS" in
		macos)
			# o cask baixa o app; a licença do Ableton vem do login na sua conta
			pkg_install ableton-live-suite rekordbox soulseek
			ok "M-Track e Pioneer DDJ não precisam de driver no Mac"
			;;
	esac
}

do_hardware() {
	step "Hardware"
	case "$OS" in
		macos)
			system_profiler SPDisplaysDataType 2>/dev/null | sed -n 's/^ *Chipset Model: /placa de vídeo: /p' | while read -r l; do ok "$l"; done
			ok "no Mac os drivers vêm com o sistema"
			local pend; pend="$(softwareupdate -l 2>&1 | grep -E '^\s*\* ' || true)"
			if [ -n "$pend" ]; then warn "atualizações do macOS pendentes (inclui drivers):"; printf '      %s\n' "$pend"; warn "rode: sudo softwareupdate -ia"
			else ok "macOS em dia"; fi
			;;
		wsl)
			ok "no WSL a placa de vídeo é a do Windows: o instalador do Windows (item Hardware) confere os drivers"
			has nvidia-smi && ok "NVIDIA visível no WSL: $(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null)"
			;;
		linux)
			has lspci || pkg_install pciutils
			local gpus; gpus="$(lspci -nnk 2>/dev/null | grep -EA3 'VGA|3D controller|Display controller')"
			if [ -z "$gpus" ] && [ "$DRY" = 0 ]; then warn "não achei placa de vídeo pelo lspci"; return; fi
			printf '%s\n' "$gpus" | grep -E 'VGA|3D|Display' | sed 's/^[0-9a-f:.]* //' | while read -r l; do ok "placa de vídeo: $l"; done
			printf '%s\n' "$gpus" | grep 'Kernel driver in use' | sed 's/^\s*//' | while read -r l; do ok "$l"; done

			if grep -qi nvidia <<<"$gpus"; then
				if has nvidia-smi && nvidia-smi >/dev/null 2>&1; then
					ok "driver NVIDIA ativo: $(nvidia-smi --query-gpu=driver_version --format=csv,noheader)"
				elif ask_yn "Placa NVIDIA sem o driver oficial. Instalar o driver recomendado?" s; then
					case "$PM" in
						apt)
							pkg_install ubuntu-drivers-common
							run sudo ubuntu-drivers install || falhou "driver NVIDIA (ubuntu-drivers)" ;;
						dnf)
							run_sh 'sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm' \
								&& pkg_install akmod-nvidia xorg-x11-drv-nvidia-cuda || falhou "driver NVIDIA (RPM Fusion)" ;;
						pacman)
							# Manjaro: o mhwd escolhe o driver certo pro kernel e pra placa híbrida
							if has mhwd; then run sudo mhwd -a pci nonfree 0300 || falhou "driver NVIDIA (mhwd)"
							else pkg_install nvidia-open nvidia-utils; fi ;;
					esac
					warn "reinicie o computador pro driver NVIDIA carregar"
				fi
			fi
			# Pelo código do fabricante: procurar "ATI" no texto casava com "compATIble"
			if grep -qE '(VGA|3D|Display).*\[1002:' <<<"$gpus"; then
				ok "AMD usa o driver amdgpu do próprio kernel; instalando Mesa/Vulkan atualizados"
				case "$PM" in
					apt) pkg_install mesa-vulkan-drivers mesa-utils ;;
					dnf) pkg_install mesa-vulkan-drivers mesa-dri-drivers ;;
					pacman) pkg_install mesa vulkan-radeon ;;
				esac
			fi
			if grep -qE '(VGA|3D|Display).*\[8086:' <<<"$gpus"; then
				ok "Intel usa o driver do próprio kernel; instalando Mesa/Vulkan atualizados"
				case "$PM" in
					apt) pkg_install mesa-vulkan-drivers intel-media-va-driver ;;
					dnf) pkg_install mesa-vulkan-drivers libva-intel-media-driver ;;
					pacman) pkg_install mesa vulkan-intel intel-media-driver ;;
				esac
			fi
			# firmware da placa-mãe, SSD etc.
			if has fwupdmgr; then
				run fwupdmgr refresh --force >/dev/null 2>&1 || true
				if [ "$DRY" = 0 ] && fwupdmgr get-updates >/dev/null 2>&1; then
					warn "tem atualização de firmware"
					if ask_yn "Atualizar o firmware agora? (notebook na tomada; pode pedir pra reiniciar)" n; then fwupdmgr update || falhou "firmware (fwupdmgr update)"; fi
				else ok "firmware em dia (fwupd)"; fi
			fi
			;;
	esac
}

do_macapps() {
	step "Apps do Mac (setup/Brewfile)"
	ensure_brew
	# brew bundle já pula o que estiver instalado
	run brew bundle --file "$DOTFILES/setup/Brewfile" || falhou "brew bundle (veja quais falharam acima)"
}

# kde_terminal Nome comando arquivo.desktop padrão(s/n): oferece como terminal padrão do KDE
kde_terminal() {
	has kwriteconfig6 && [ -f "/usr/share/applications/$3" ] || return 0
	[ "$(kreadconfig6 --file kdeglobals --group General --key TerminalService)" = "$3" ] && { ok "$1 já é o terminal padrão do KDE"; return 0; }
	ask_yn "Usar o $1 como terminal padrão do KDE?" "$4" || return 0
	run kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "$2"
	run kwriteconfig6 --file kdeglobals --group General --key TerminalService "$3"
	ok "$1 é o terminal padrão do KDE"
}

# kde_ctrl_alt_t Nome arquivo.desktop: o Konsole também pede esse atalho de fábrica e fica com ele;
# aqui o terminal padrão assume. Fala direto com o serviço de atalhos (precisa da sessão do KDE aberta).
kde_ctrl_alt_t() {
	local tecla=201326676 dono # Ctrl+Alt+T no Qt
	has busctl && has kreadconfig6 || return 0
	[ "$(kreadconfig6 --file kdeglobals --group General --key TerminalService)" = "$2" ] || return 0
	local k=(busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel)
	dono="$("${k[@]}" action i "$tecla" 2>/dev/null)" || return 0
	if [[ $dono == *"\"$2\""* ]]; then ok "Ctrl+Alt+T já abre o $1"; return 0; fi
	run "${k[@]}" setForeignShortcut asai 4 org.kde.konsole.desktop _launch Konsole Konsole 0
	run "${k[@]}" doRegister as 4 "$2" _launch "$1" "$1"
	run "${k[@]}" setForeignShortcut asai 4 "$2" _launch "$1" "$1" 1 "$tecla"
	ok "Ctrl+Alt+T abre o $1"
}

do_ghostty() {
	step "Ghostty"
	case "$PM" in
		brew) ensure_brew; if pkg_installed ghostty; then ok "já instalado"; else run brew install --cask ghostty || falhou "Ghostty"; fi ;;
		*) pkg_install ghostty ;;
	esac
	if [ "$DRY" = 0 ] && [ "$OS" = linux ] && ! has ghostty; then warn "Ghostty: sem pacote nesta distro (veja https://ghostty.org/docs/install)"; return; fi
	kde_terminal Ghostty ghostty com.mitchellh.ghostty.desktop s
	kde_ctrl_alt_t Ghostty com.mitchellh.ghostty.desktop
	ok "config em ~/.config/ghostty/config (item dotfiles)"
}

do_ratty() {
	step "Ratty"
	if [ "$PM" = pacman ]; then
		pkg_install ratty # Arch/Manjaro têm pacote pronto: não precisa compilar
	else
		local cargo="${HOME}/.cargo/bin/cargo"; has cargo && cargo="$(command -v cargo)"
		if [ "$DRY" = 0 ] && [ ! -x "$cargo" ]; then falhou "Ratty: precisa do Rust (marque o item rust)"; return; fi
		# --locked: usa as versões testadas pelo autor; roda de novo pra atualizar
		run "$cargo" install --locked ratty || falhou "Ratty (cargo install)"
	fi
	grep -qi "JetBrainsMono Nerd" <<<"$(fc-list 2>/dev/null)" || do_prompt
	# bin/ratty escolhe a placa de vídeo; o atalho do menu passa a abrir por ele
	if [ "$OS" = linux ] && [ -f /usr/share/applications/ratty.desktop ]; then
		local apps="$HOME/.local/share/applications" w="$HOME/.local/bin/ratty"
		run mkdir -p "$apps" "$HOME/.local/bin"
		if [ -e "$w" ] && [ ! -L "$w" ]; then warn "$w já existe e não é link; não mexi"
		else run ln -sfn "$DOTFILES/bin/ratty" "$w"; fi
		run_sh "sed -E 's|^(Try)?Exec=ratty|\\1Exec=$w|' /usr/share/applications/ratty.desktop > '$apps/ratty.desktop'" || falhou "atalho do Ratty"
	fi
	kde_terminal Ratty "$HOME/.local/bin/ratty" ratty.desktop n
	ok "config em ~/.config/ratty/ratty.toml (item dotfiles). Fora do KDE, escolha o terminal padrão nas configurações do sistema"
}

do_tailscale() {
	step "Tailscale"
	if has tailscale; then ok "já instalado"; return; fi
	case "$OS" in
		macos) ensure_brew; run brew install --cask tailscale-app || falhou "Tailscale" ;;
		linux) run_sh 'curl -fsSL https://tailscale.com/install.sh | sh' && run sudo tailscale up || falhou "Tailscale" ;;
	esac
}

do_nas() {
	step "NAS"
	local conf_dir="$HOME/.config/nas" conf="$HOME/.config/nas/config"
	local NAS_HOST="" NAS_USER="" NAS_SHARES="sharedmusic projects backup" NAS_MOUNT="$HOME/nas"
	# shellcheck disable=SC1090
	[ -f "$conf" ] && source "$conf"

	if [ "$DRY" = 1 ]; then
		printf '%s  (perguntaria endereço, usuário e pastas do NAS, salvaria em %s e montaria as pastas)%s\n' "$DIM" "$conf" "$R"
		return
	fi

	echo "  Endereço do NAS: IP da rede (ex: 192.168.x.x), nome na rede ou nome no Tailscale."
	read -r -p "  Endereço [${NAS_HOST}]: " a; NAS_HOST="${a:-$NAS_HOST}"
	read -r -p "  Usuário do NAS [${NAS_USER:-$USER}]: " a; NAS_USER="${a:-${NAS_USER:-$USER}}"
	# Nomes das pastas LÁ NO NAS (não é caminho); um valor salvo errado volta pro padrão
	[[ $NAS_SHARES =~ ^[A-Za-z0-9._\ -]+$ ]] || NAS_SHARES="sharedmusic projects backup"
	echo "  Nomes das pastas compartilhadas no NAS, separados por espaço (só os nomes, não é caminho)."
	while true; do
		read -r -p "  Pastas do NAS [${NAS_SHARES}]: " a; a="${a:-$NAS_SHARES}"
		if [[ $a =~ ^[A-Za-z0-9._\ -]+$ ]]; then NAS_SHARES="$a"; break; fi
		warn "use só os nomes das pastas do NAS, sem / ou \\ (ex.: sharedmusic projects backup)"
	done
	echo "  Pasta DESTE computador onde o conteúdo do NAS vai aparecer."
	while true; do
		read -r -p "  Montar em [${NAS_MOUNT}]: " a; a="${a:-$NAS_MOUNT}"
		a="${a/#\~/$HOME}"
		if [[ $a == /* && $a != *\\* ]]; then NAS_MOUNT="$a"; break; fi
		warn "use um caminho do Linux/Mac começando com / ou ~ (ex.: ~/nas)"
	done
	[ -z "$NAS_HOST" ] && { falhou "NAS: sem endereço"; return; }

	mkdir -p "$conf_dir" "$NAS_MOUNT"
	cat > "$conf" <<EOF
# Config do comando \`nas\` (gerado pelo install.sh)
NAS_HOST="$NAS_HOST"
NAS_USER="$NAS_USER"
NAS_SHARES="$NAS_SHARES"
NAS_MOUNT="$NAS_MOUNT"
EOF
	ok "config salva em $conf"

	if [ "$OS" = macos ]; then
		ok "No Mac a senha fica no Chaves (Keychain): o primeiro \`nas mount\` pergunta e guarda."
	else
		pkg_install cifs-utils
		local cred="$conf_dir/credentials"
		if [ ! -f "$cred" ] || ask_yn "Trocar a senha salva do NAS?" n; then
			local pw
			read -r -s -p "  Senha do NAS pra $NAS_USER (fica só em $cred, com permissão 600): " pw; echo
			( umask 077; printf 'username=%s\npassword=%s\n' "$NAS_USER" "$pw" > "$cred" )
			unset pw
			ok "senha salva em $cred"
		fi
		local def_fstab=n
		if ask_yn "Montar as pastas automaticamente ao ligar (adiciona no /etc/fstab)?$([ "$OS" = wsl ] && echo ' No WSL o recomendado é não')" "$def_fstab"; then
			local s line
			for s in $NAS_SHARES; do
				mkdir -p "$NAS_MOUNT/$s"
				line="//$NAS_HOST/$s $NAS_MOUNT/$s cifs credentials=$cred,uid=$(id -u),gid=$(id -g),iocharset=utf8,nofail,_netdev 0 0"
				if grep -qF "//$NAS_HOST/$s " /etc/fstab; then
					ok "$s já está no fstab"
				else
					echo "$line" | sudo tee -a /etc/fstab >/dev/null && ok "$s adicionado ao fstab"
				fi
			done
			has systemctl && sudo systemctl daemon-reload 2>/dev/null || true
		fi
	fi

	if ask_yn "Montar as pastas agora?" s; then
		"$DOTFILES/bin/nas" mount || falhou "NAS: não montou (o NAS está ligado e na mesma rede/Tailscale?)"
	fi
}


# ---------- --doctor: só confere, não instala nem muda nada ----------
doctor() {
	local probs=0 l src dst t
	bad() { err "$1"; probs=$((probs + 1)); }
	step "Links do repositório"
	for l in "${LINKS[@]}"; do
		src="$DOTFILES/${l%%|*}"; dst="${l#*|}"
		if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then ok "${dst/#$HOME/\~}"
		elif [ -e "$dst" ]; then bad "${dst/#$HOME/\~} existe mas não é link pro repositório (item dotfiles)"
		else bad "${dst/#$HOME/\~} não existe (item dotfiles)"; fi
	done
	step "Programas"
	for t in git curl vim nvim tmux rg fzf jq gh glab starship node uv cargo claude; do
		has "$t" && ok "$t" || bad "$t não encontrado"
	done
	if [ "$OS" = macos ]; then has pbcopy && ok "pbcopy" || bad "pbcopy não encontrado"
	elif has wl-copy || has xclip; then ok "área de transferência: $(has wl-copy && echo wl-copy || echo xclip)"
	else bad "sem wl-copy nem xclip: copiar no tmux não chega na área de transferência"; fi
	step "Terminal"
	if [ "$OS" = wsl ]; then
		# No WSL quem desenha a tela é o Windows Terminal: a fonte tem que estar no Windows
		if compgen -G "/mnt/c/Windows/Fonts/JetBrainsMonoNerd*" >/dev/null || compgen -G "/mnt/c/Users/*/AppData/Local/Microsoft/Windows/Fonts/JetBrainsMonoNerd*" >/dev/null; then
			ok "JetBrainsMono Nerd Font (instalada no Windows)"
		else
			bad "falta a JetBrainsMono Nerd Font no Windows (instalar.ps1, item da fonte): ícones do prompt viram quadradinho"
		fi
	elif has fc-list; then
		[ "$(fc-list 2>/dev/null | grep -ci "JetBrainsMono Nerd")" -gt 0 ] && ok "JetBrainsMono Nerd Font" || bad "falta a JetBrainsMono Nerd Font (item prompt): ícones do prompt viram quadradinho"
	fi
	infocmp tmux-256color >/dev/null 2>&1 && ok "terminfo tmux-256color" || bad "sem terminfo tmux-256color (pacote ncurses-term)"
	step "Esta máquina"
	if git config -f "$HOME/.gitconfig.local" user.email >/dev/null 2>&1; then ok "e-mail do git: $(git config -f "$HOME/.gitconfig.local" user.email)"
	else bad "sem e-mail desta máquina no ~/.gitconfig.local (item maquina)"; fi
	if [ -x "$DOTFILES/bin/segredo" ]; then
		"$DOTFILES/bin/segredo" check | while read -r line; do printf '    %s\n' "$line"; done
		[ "$("$DOTFILES/bin/segredo" check | grep -c "✗")" -gt 0 ] && probs=$((probs + 1))
	fi
	echo
	if [ "$probs" -eq 0 ]; then printf '   %s★ tudo certo ★%s\n' "$NEON$B" "$R"; return 0; fi
	printf '   %s%s coisa(s) pra arrumar acima%s\n' "$YLW$B" "$probs" "$R"; return 1
}

# ================= MENU =================

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; }

list_items() {
	local i
	for i in "${ITENS[@]}"; do
		item_ok_here "$i" || continue
		printf '  %s%s%s %s%-10s%s %s%s%s\n' "$([ "$(item_field "$i" 3)" = 1 ] && echo "$NEON★" || echo "$GREY☆")" "" "$R" \
			"$TEAL$B" "$(item_field "$i" 0)" "$R" "$LILAC" "$(item_field "$i" 1)" "$R"
	done
}

SEL=()
banner() {
	printf '\n   %s★ ⋆✮%s %s%sconfigfiles%s %s✮⋆ ★%s\n' "$PINK" "$R" "$WHT" "$B" "$R" "$PINK" "$R"
	printf '   %s%s ☣ %s %s%s%s %s %s%s%s %s %s\n\n' "$BGNEON$BLK$B" "" "${USER:-ana} " "$R" \
		"$BGPATH$WHT" " ~/configfiles " "$R" "$BGTEAL$WHT" " $OS " "$R" "$YLW" "✮⋆$R"
}
menu() {
	local ids=() descs=() cats=() i n cur=0 key rest last
	for i in "${ITENS[@]}"; do
		item_ok_here "$i" || continue
		ids+=("$(item_field "$i" 0)"); descs+=("$(item_field "$i" 1)"); SEL+=("$(item_field "$i" 3)"); cats+=("$(item_field "$i" 4)")
	done
	trap 'printf "%s" "$CUR_SHOW"' EXIT
	printf '%s' "$CUR_HIDE"
	while true; do
		printf '\e[H\e[2J'
		banner
		last=''
		for n in "${!ids[@]}"; do
			if [ "${cats[$n]}" != "$last" ]; then
				printf '   %s⋆ %s ⋆%s\n' "$YLW" "${cats[$n]}" "$R"; last="${cats[$n]}"
			fi
			local line='' rowbg=''
			[ "$n" = "$cur" ] && rowbg="$BGSEL"
			if [ "$n" = "$cur" ]; then line+="$rowbg$PINK$B ❯ $R"; else line+="   "; fi
			if [ "${SEL[$n]}" = 1 ]; then line+="$rowbg$NEON★ $R"; else line+="$rowbg$GREY☆ $R"; fi
			line+="$rowbg$TEAL$B$(printf '%-10s' "${ids[$n]}")$R"
			if [ "${SEL[$n]}" = 1 ]; then line+="$rowbg$LILAC ${descs[$n]} $R"; else line+="$rowbg$GREY ${descs[$n]} $R"; fi
			printf '%s\n' "$line"
		done
		printf '\n   %s↑↓%s %smover%s  %sespaço%s %smarcar%s  %sa%s %stodos%s  %sn%s %snenhum%s  %senter%s %sinstalar%s  %sq%s %ssair%s\n' \
			"$PINK$B" "$R" "$GREY" "$R" "$PINK$B" "$R" "$GREY" "$R" "$PINK$B" "$R" "$GREY" "$R" \
			"$PINK$B" "$R" "$GREY" "$R" "$NEON$B" "$R" "$GREY" "$R" "$PINK$B" "$R" "$GREY" "$R"
		IFS= read -rsn1 key || break
		if [ "$key" = $'\e' ]; then IFS= read -rsn2 -t 1 rest || true; key+="$rest"; fi
		case "$key" in
			$'\e[A'|k) cur=$(( (cur - 1 + ${#ids[@]}) % ${#ids[@]} )) ;;
			$'\e[B'|j) cur=$(( (cur + 1) % ${#ids[@]} )) ;;
			' '|x) SEL[cur]=$(( 1 - SEL[cur] )) ;;
			'') break ;;
			a|A) for n in "${!SEL[@]}"; do SEL[n]=1; done ;;
			n|N) for n in "${!SEL[@]}"; do SEL[n]=0; done ;;
			q|Q) printf '%s\n' "$CUR_SHOW"; exit 0 ;;
			[1-9]) (( key <= ${#ids[@]} )) && { cur=$((key - 1)); SEL[cur]=$(( 1 - SEL[cur] )); } ;;
		esac
	done
	printf '%s' "$CUR_SHOW"
	CHOSEN=()
	for n in "${!ids[@]}"; do [ "${SEL[$n]}" = 1 ] && CHOSEN+=("${ids[$n]}"); done
}

# ================= MAIN =================

CHOSEN=()
MODE=menu
while [ $# -gt 0 ]; do
	case "$1" in
		--all) MODE=all ;;
		--only) shift; IFS=',' read -r -a CHOSEN <<<"${1:-}"; MODE=only ;;
		--only=*) IFS=',' read -r -a CHOSEN <<<"${1#--only=}"; MODE=only ;;
		--dry-run) DRY=1 ;;
		-y|--yes) YES=1 ;;
		--list) list_items; exit 0 ;;
		--doctor) doctor; exit $? ;;
		-h|--help) usage; exit 0 ;;
		*) err "opção desconhecida: $1"; usage; exit 1 ;;
	esac
	shift
done

case "$MODE" in
	all) for i in "${ITENS[@]}"; do item_ok_here "$i" && CHOSEN+=("$(item_field "$i" 0)"); done ;;
	menu) if [ -t 0 ]; then menu; else err "sem terminal pra mostrar o menu; use --all ou --only"; exit 1; fi ;;
	only) for c in "${CHOSEN[@]}"; do
			found=0; for i in "${ITENS[@]}"; do [ "$(item_field "$i" 0)" = "$c" ] && item_ok_here "$i" && found=1; done
			[ "$found" = 1 ] || { err "item '$c' não existe ou não serve pra $OS (veja --list)"; exit 1; }
		done ;;
esac

[ ${#CHOSEN[@]} -eq 0 ] && { warn "nada marcado"; exit 0; }
printf '\n   %s★ vou instalar%s %s%s%s%s\n' "$PINK$B" "$R" "$TEAL" "${CHOSEN[*]}" "$R" "$([ "$DRY" = 1 ] && printf '  %s(só mostrando, dry-run)%s' "$YLW" "$R")"

# Pede a senha do sudo uma vez no começo (não precisa no Mac se só tiver brew)
PRECISA_SUDO=0
for c in "${CHOSEN[@]}"; do case "$c" in dotfiles|maquina|node|ai|rust) ;; *) PRECISA_SUDO=1 ;; esac; done
if [ "$DRY" = 0 ] && [ "$OS" != macos ] && [ "$PRECISA_SUDO" = 1 ]; then
	sudo -v || { err "precisa de sudo"; exit 1; }
	# Mantém o sudo ativo até o fim, pra senha ser pedida uma vez só
	( while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null; sleep 50; done ) >/dev/null 2>&1 &
fi

for c in "${CHOSEN[@]}"; do "do_$c"; done

echo
if [ ${#FALHAS[@]} -gt 0 ]; then
	printf '   %s╭─ ✧ quase lá ✧ ─────────────────────────────╮%s\n' "$YLW" "$R"
	for f in "${FALHAS[@]}"; do printf '   %s│%s %s✗%s %s\n' "$YLW" "$R" "$RED" "$R" "$f"; done
	printf '   %s│%s %srode de novo depois de resolver: o que já foi instalado é pulado%s\n' "$YLW" "$R" "$GREY" "$R"
	printf '   %s╰─────────────────────────────────────────────╯%s\n' "$YLW" "$R"
	exit 1
else
	printf '   %s╭─────────────────────────────────────────────╮%s\n' "$PINK" "$R"
	printf '   %s│%s  %s★ ⋆✮ pronto! ✮⋆ ★%s\n' "$PINK" "$R" "$NEON$B" "$R"
	printf '   %s│%s  %sabra um terminal novo (ou rode: exec %s -l)%s\n' "$PINK" "$R" "$LILAC" "$([ "$OS" != macos ] && [ "$(basename "${SHELL:-}")" = zsh ] && echo zsh || echo bash)" "$R"
	printf '   %s╰─────────────────────────────────────────────╯%s\n' "$PINK" "$R"
fi
