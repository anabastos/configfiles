#!/usr/bin/env bash
# WSL: Linux rodando dentro do Windows. Carregado depois do linux.sh.

# Abrir arquivos/pastas/links no Windows (wslview vem do pacote wslu)
if command -v wslview >/dev/null 2>&1; then
	open() { wslview "$@"; }
	export BROWSER=wslview
else
	open() { explorer.exe "$(wslpath -w "${1:-.}")" 2>/dev/null; true; }
fi

# Área de transferência do Windows
clipcopy() { clip.exe; }

# Sua pasta de usuário do Windows: `win` entra nela.
# Chamar o cmd.exe é lento, então o caminho fica guardado em ~/.cache/winhome.
_cache="$HOME/.cache/winhome"
if [ -s "$_cache" ]; then
	WINHOME="$(cat "$_cache")"
elif command -v cmd.exe >/dev/null 2>&1; then
	WINHOME="$(wslpath "$(cd /mnt/c 2>/dev/null || true; cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')" 2>/dev/null)"
	[ -d "$WINHOME" ] && mkdir -p "$HOME/.cache" && printf '%s' "$WINHOME" > "$_cache"
fi
unset _cache
if [ -d "$WINHOME" ]; then
	export WINHOME
	alias win='cd "$WINHOME"'
	alias windown='cd "$WINHOME/Downloads"'
fi
