#!/usr/bin/env bash
# Linux (inclusive WSL, que carrega o wsl.sh depois deste).

# Autocomplete do bash (o ~/.bashrc padrão do Ubuntu fazia isso); o zsh tem o dele
if [ -n "${BASH_VERSION:-}" ] && ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		source /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		source /etc/bash_completion
	fi
fi

# Deixa o `less` abrir .gz, .tar etc. (também vinha do Ubuntu)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# `open` igual ao do Mac (no Debian/Ubuntu /usr/bin/open é outra coisa: openvt)
open() { xdg-open "$@" >/dev/null 2>&1 & }

# Copiar para a área de transferência
clipcopy() {
	if command -v wl-copy >/dev/null 2>&1; then wl-copy
	elif command -v xclip >/dev/null 2>&1; then xclip -selection clipboard
	elif command -v xsel >/dev/null 2>&1; then xsel --clipboard --input
	else echo "instale wl-clipboard ou xclip" >&2; return 1
	fi
}

# IP local
# (`hostname -I` não existe no Arch/Manjaro)
localip() { ip -4 route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p'; }

# Atualiza o sistema com o gerenciador que existir
if command -v apt >/dev/null 2>&1; then
	alias update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y'
elif command -v dnf >/dev/null 2>&1; then
	alias update='sudo dnf upgrade --refresh -y'
elif command -v pacman >/dev/null 2>&1; then
	alias update='sudo pacman -Syu'
fi
