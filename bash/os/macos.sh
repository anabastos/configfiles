#!/usr/bin/env bash
# Só no macOS.

# Copiar para a área de transferência (usado pelo alias `c`)
clipcopy() { pbcopy; }

alias app="cd ~/Applications"

# IP local
alias localip="ipconfig getifaddr en0"

# Atualiza macOS, Homebrew e pacotes globais do npm
alias update='sudo softwareupdate -i -a; brew update && brew upgrade && brew cleanup; npm update -g'

# Google Chrome
alias chrome='/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome'
alias canary='/Applications/Google\ Chrome\ Canary.app/Contents/MacOS/Google\ Chrome\ Canary'

# JavaScriptCore REPL
jscbin="/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Resources/jsc"
[ -e "${jscbin}" ] && alias jsc="${jscbin}"
unset jscbin

# Interfaces de rede ativas
alias ifactive="ifconfig | pcregrep -M -o '^[^\t:]+:([^\n]|\n\t)*status: active'"

# Esvazia a lixeira de todos os volumes e limpa o histórico de downloads em quarentena
alias emptytrash="sudo rm -rfv /Volumes/*/.Trashes; sudo rm -rfv ~/.Trash; sqlite3 ~/Library/Preferences/com.apple.LaunchServices.QuarantineEventsV* 'delete from LSQuarantineEvent'"

# Spotlight
alias spotoff="sudo mdutil -a -i off"
alias spoton="sudo mdutil -a -i on"

# Volume
alias stfu="osascript -e 'set volume output muted true'"
alias pumpitup="osascript -e 'set volume output volume 100'"

# Bloqueia a tela
alias afk="pmset displaysleepnow"
