#!/usr/bin/env bash
# Mostra a arte de boas-vindas com um arco-íris na diagonal que corre por
# alguns quadros e com faíscas brancas piscando, e para colorida.
#
#   prompt/art.sh [arquivo]        (padrão: prompt/art.txt ao lado deste script)
#
# ART_FRAMES=0 desliga a animação (só pinta). Sem terminal, com NO_COLOR ou
# TERM=dumb, imprime a arte pura. Truecolor quando o terminal anuncia
# (COLORTERM=truecolor); senão, 256 cores.
art="${1:-$(dirname "${BASH_SOURCE[0]}")/art.txt}"
[ -r "$art" ] || exit 0

if [ ! -t 1 ] || [ -n "${NO_COLOR:-}" ] || [ "${TERM:-dumb}" = dumb ]; then
	cat "$art"
	exit 0
fi

frames="${ART_FRAMES:-12}"
case "$COLORTERM" in truecolor | 24bit) tc=1 ;; *) tc=0 ;; esac
# Dentro do tmux o COLORTERM pode não chegar, mas o tmux.conf liga RGB
[ -n "${TMUX:-}" ] && tc=1

printf '\033[?25l' # esconde o cursor durante a animação
trap 'printf "\033[0m\033[?25h"' EXIT INT TERM

awk -v frames="$frames" -v tc="$tc" -v seed="$RANDOM" '
	function chan(v) { v = int(v); return v < 0 ? 0 : (v > 255 ? 255 : v) }
	function color(r, g, b) {
		if (tc) return sprintf("\033[38;2;%d;%d;%dm", r, g, b)
		return sprintf("\033[38;5;%dm", 16 + 36 * int(r / 51) + 6 * int(g / 51) + int(b / 51))
	}
	function frame(phase, sparkle,    y, x, line, out, c, t, n) {
		for (y = 1; y <= NR; y++) {
			line = L[y]; out = ""; n = length(line)
			for (x = 1; x <= n; x++) {
				c = substr(line, x, 1)
				if (c == " ") { out = out c; continue }
				if (sparkle && rand() < 0.035) { out = out "\033[1;38;2;255;255;255m" c "\033[22m"; continue }
				t = 0.07 * (x + 2 * y) + phase
				out = out color(chan(sin(t) * 127 + 128), chan(sin(t + 2.094) * 127 + 128), chan(sin(t + 4.189) * 127 + 128)) c
			}
			printf "%s\033[0m\033[K\n", out
		}
	}
	{ L[NR] = $0 }
	END {
		srand(seed)
		if (frames < 1) { frame(0, 0); exit }
		for (f = 0; f < frames; f++) {
			if (f > 0) printf "\033[%dA", NR
			frame(f * 0.45, 1)
			fflush()
			system("sleep 0.04")
		}
		printf "\033[%dA", NR
		frame(frames * 0.45, 0)
	}
' "$art"
