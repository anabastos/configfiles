#!/usr/bin/env bash
# Primeiro passo numa máquina nova (Mac, Linux ou WSL):
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/anabastos/configfiles/master/bootstrap.sh)"
#
# Instala o git se faltar, clona (ou atualiza) o repositório em ~/configfiles
# e abre o menu do install.sh. Argumentos são repassados: ... -- --only dotfiles,node

set -euo pipefail
REPO="https://github.com/anabastos/configfiles"
DEST="${CONFIGFILES_DIR:-$HOME/configfiles}"
BRANCH="${CONFIGFILES_BRANCH:-}" # vazio = a branch padrão; serve pra testar um PR numa máquina nova

if ! command -v git >/dev/null 2>&1; then
	echo "==> Instalando git"
	if [ "$(uname -s)" = Darwin ]; then
		xcode-select --install || true
		echo "Termine a instalação das ferramentas do Xcode e rode este comando de novo."; exit 1
	elif command -v apt-get >/dev/null; then sudo apt-get update -qq && sudo apt-get install -y git curl
	elif command -v dnf >/dev/null; then sudo dnf install -y git curl
	elif command -v pacman >/dev/null; then sudo pacman -S --needed --noconfirm git curl
	else echo "Instale o git e rode de novo."; exit 1
	fi
fi

if [ -d "$DEST/.git" ]; then
	echo "==> Atualizando $DEST"
	git -C "$DEST" pull --ff-only
else
	echo "==> Clonando em $DEST"
	git clone ${BRANCH:+--branch "$BRANCH"} "$REPO" "$DEST"
fi

exec "$DEST/install.sh" "$@"
