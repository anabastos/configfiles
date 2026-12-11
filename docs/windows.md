# Windows

Tudo que dá pra fazer no Windows com o `windows/instalar.ps1`: programas pelo **winget**, drivers, NAS, o prompt
bonito no PowerShell e no cmd, e o WSL. Pro terminal Linux dentro do Windows, veja [wsl.md](wsl.md).
Volta pro [README](../readme.md).

## Índice

- [Antes de tudo: abrir o PowerShell](#antes-de-tudo-abrir-o-powershell)
- [1. Instalar tudo num Windows novo](#1-instalar-tudo-num-windows-novo)
   - [Teclas do menu](#teclas-do-menu)
- [2. Instalar só alguns itens](#2-instalar-só-alguns-itens)
- [3. Prompt bonito no PowerShell e no cmd](#3-prompt-bonito-no-powershell-e-no-cmd)
- [4. Placa de vídeo e drivers](#4-placa-de-vídeo-e-drivers)
- [5. NAS como unidades M:, P: e B:](#5-nas-como-unidades-m-p-e-b)
- [6. Música e DJ](#6-música-e-dj)
- [7. WSL](#7-wsl)
- [8. Atualizar](#8-atualizar)
- [9. Tudo que o instalador do Windows instala](#9-tudo-que-o-instalador-do-windows-instala)
- [10. Arquivos que ele mexe no seu PC](#10-arquivos-que-ele-mexe-no-seu-pc)
- [11. Problemas comuns](#11-problemas-comuns)

## Antes de tudo: abrir o PowerShell

Menu Iniciar → digite **PowerShell** → abra. Não precisa ser como administrador: quando algum programa precisar, o
Windows pergunta. Todos os comandos deste guia são colados nessa janela.

## 1. Instalar tudo num Windows novo

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1
```

| Parte do comando | O que faz |
|---|---|
| `irm <endereço>` | `Invoke-RestMethod`: baixa o instalador mais novo do GitHub |
| `-OutFile $env:TEMP\instalar.ps1` | salva na pasta temporária do Windows |
| `powershell -ExecutionPolicy Bypass -File …` | roda o arquivo só desta vez, sem mudar a regra de scripts do Windows |

Abre o menu. Os itens marcados (★) já são o setup completo. Rode quantas vezes quiser: o que já está instalado é pulado
(`winget list` antes de cada um) e no fim aparece o resumo do que falhou.

**Sem PowerShell:** baixe o repositório e dê dois cliques em `windows\INSTALAR.cmd` (ele roda o mesmo arquivo).

### Teclas do menu

| Tecla | Faz |
|---|---|
| ↑ ↓ | mexe o seletor |
| espaço | marca ★ / desmarca ☆ |
| `c` | marca ou desmarca a categoria inteira do item selecionado |
| `a` / `n` | marca tudo / desmarca tudo |
| Enter | instala o que está marcado |
| `q` | sai sem instalar |

## 2. Instalar só alguns itens

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Lista
```

O `-Lista` mostra cada item com o **código** (a terceira coluna). Pra instalar só alguns, passe os códigos separados por vírgula:

```powershell
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "AlphaTheta.rekordbox,Soulseek.SoulseekQt,hardware"
```

| Opção | O que faz |
|---|---|
| (nenhuma) | abre o menu |
| `-Lista` | só mostra os itens e os códigos |
| `-Somente "a,b,c"` | instala só esses, sem menu |
| `-Tudo` | instala tudo que vem marcado, sem menu |

## 3. Prompt bonito no PowerShell e no cmd

```powershell
irm https://raw.githubusercontent.com/anabastos/configfiles/master/windows/instalar.ps1 -OutFile $env:TEMP\instalar.ps1
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "Starship.Starship,chrisant996.Clink,DEVCOM.JetBrainsMonoNerdFont,promptwin"
```

Depois abra uma **janela nova** do PowerShell ou do cmd. O que acontece, na ordem:

1. **Starship** (`Starship.Starship`): o programa que desenha o prompt.
2. **Clink** (`chrisant996.Clink`): deixa o cmd usar o Starship.
3. **JetBrainsMono Nerd Font** (`DEVCOM.JetBrainsMonoNerdFont`): a fonte com os ícones.
4. **promptwin**:
   - baixa o tema do repositório pra `%USERPROFILE%\.config\starship.toml` e a arte pra `%USERPROFILE%\.config\configfiles\art.txt`;
   - se o Windows estiver bloqueando scripts, libera só pro seu usuário (`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`);
   - põe um bloco marcado `# >>> configfiles` no perfil do Windows PowerShell e do PowerShell 7 (arte de arco-íris,
     boas-vindas e Starship). Rodar de novo **troca** o bloco, não duplica; o resto do perfil é seu;
   - cria `%LOCALAPPDATA%\clink\starship.lua` (o cmd passa a usar o Starship);
   - troca a fonte do Windows Terminal em todas as abas e guarda a config antiga em `settings.json.bak-configfiles`.

**Atualizar o tema** quando ele mudar no repositório: rode o mesmo comando de novo.

## 4. Placa de vídeo e drivers

```powershell
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "hardware"
```

Só confere e abre o lugar certo, não instala driver sozinho:

| O quê | O que ele faz |
|---|---|
| Placa de vídeo | mostra modelo, versão e data do driver; amarelo se tiver mais de 6 meses |
| NVIDIA | abre o NVIDIA app (ou a página pra baixar) |
| AMD | abre o AMD Adrenalin se o driver estiver velho (ou a página com Auto-Detect) |
| Intel | instala o Intel Driver & Support Assistant (`Intel.IntelDriverAndSupportAssistant`) |
| Placa-mãe | mostra fabricante e modelo |
| Áudio (M-Track, Push, controladoras…) | diz se o driver está ok |
| Qualquer dispositivo com erro | lista e abre *Windows Update → Atualizações opcionais* |

## 5. NAS como unidades M:, P: e B:

```powershell
powershell -ExecutionPolicy Bypass -File $env:TEMP\instalar.ps1 -Somente "nas"
```

| Pergunta | Resposta |
|---|---|
| Endereço do NAS | `192.168.15.9` (só o IP, sem `http://`) ou o nome no Tailscale |
| Usuário | o login do painel da Ugreen |
| Usar essas letras? | Enter (`sharedmusic` → `M:`, `projects` → `P:`, `backup` → `B:`) |
| Senha | digitada no `cmdkey`; fica no Gerenciador de Credenciais do Windows |

Usa `net use <letra>: \\<nas>\<pasta> /persistent:yes`: as unidades voltam sozinhas quando o PC liga.

## 6. Música e DJ

Os itens da categoria **Musica**: rekordbox e SoulseekQt pelo winget; o **Ableton Live 12 Suite** abre a sua conta
(Licenses & Packs → Live 12 Suite → Windows → Download), porque não tem pacote no winget; o **driver da M-Track Solo/Duo**
abre a página oficial da M-Audio (instale **antes** de ligar a interface no USB). Todos pulam se já estiverem instalados.

## 7. WSL

O item **WSL + Ubuntu** roda `wsl --install -d Ubuntu --no-launch`; o item **Configfiles no WSL** entra no Ubuntu e roda
`git clone` + `install.sh` lá dentro. Depois de instalar o WSL é preciso **reiniciar** e abrir o Ubuntu uma vez pra criar
o usuário. Arch e o resto: [wsl.md](wsl.md).

## 8. Atualizar

```powershell
winget upgrade --all
```

Atualiza todos os programas instalados pelo winget. Pra pegar **itens novos** do repositório, rode o
[1](#1-instalar-tudo-num-windows-novo) de novo; pro **tema do prompt**, o [3](#3-prompt-bonito-no-powershell-e-no-cmd).

## 9. Tudo que o instalador do Windows instala

Lista gerada a partir do `windows/instalar.ps1`. ✅ = vem marcado no menu.

| Categoria | Programa | Código (`-Somente`) | Como instala | Padrão |
|---|---|---|---|:-:|
| Dev | Git | `Git.Git` | winget `Git.Git` | ✅ |
| Dev | VS Code | `Microsoft.VisualStudioCode` | winget `Microsoft.VisualStudioCode` | ✅ |
| Dev | Visual Studio 2026 Community | `Microsoft.VisualStudio.Community` | winget `Microsoft.VisualStudio.Community` | ✅ |
| Dev | .NET 10 SDK | `Microsoft.DotNet.SDK.10` | winget `Microsoft.DotNet.SDK.10` | ✅ |
| Dev | nvm-windows + Node.js LTS | `CoreyButler.NVMforWindows` | winget `CoreyButler.NVMforWindows` | ✅ |
| Dev | Node.js LTS avulso (so se NAO usar o nvm) | `OpenJS.NodeJS.LTS` | winget `OpenJS.NodeJS.LTS` |  |
| Dev | Bun | `Oven-sh.Bun` | winget `Oven-sh.Bun` | ✅ |
| Dev | Python 3.14 | `Python.Python.3.14` | winget `Python.Python.3.14` | ✅ |
| Dev | uv (gerenciador de Python) | `astral-sh.uv` | winget `astral-sh.uv` | ✅ |
| Dev | Rust (rustup) | `Rustlang.Rustup` | winget `Rustlang.Rustup` | ✅ |
| Dev | Java (Temurin 25 JDK) | `EclipseAdoptium.Temurin.25.JDK` | winget `EclipseAdoptium.Temurin.25.JDK` | ✅ |
| Dev | Google Cloud SDK (gcloud) | `Google.CloudSDK` | winget `Google.CloudSDK` | ✅ |
| Dev | Docker Desktop | `Docker.DockerDesktop` | winget `Docker.DockerDesktop` | ✅ |
| Dev | Postman | `Postman.Postman` | winget `Postman.Postman` | ✅ |
| Dev | Beekeeper Studio | `beekeeper-studio.beekeeper-studio` | winget `beekeeper-studio.beekeeper-studio` | ✅ |
| Dev | Fonte JetBrainsMono Nerd Font (icones do prompt) | `DEVCOM.JetBrainsMonoNerdFont` | winget `DEVCOM.JetBrainsMonoNerdFont` | ✅ |
| Dev | Claude Code | `Anthropic.ClaudeCode` | winget `Anthropic.ClaudeCode` | ✅ |
| Dev | CLIs de IA: Codex e Copilot (npm) | `ai` | npm install -g @openai/codex @github/copilot (precisa do Node) | ✅ |
| Internet | Claude (app) | `Anthropic.Claude` | winget `Anthropic.Claude` | ✅ |
| Internet | Dia (navegador; abre a pagina de download) | `dia` | abre a página oficial do Dia (sem pacote no winget) | ✅ |
| Internet | Google Chrome | `Google.Chrome` | winget `Google.Chrome` | ✅ |
| Internet | Discord | `Discord.Discord` | winget `Discord.Discord` | ✅ |
| Internet | Telegram | `Telegram.TelegramDesktop` | winget `Telegram.TelegramDesktop` | ✅ |
| Internet | Zoom | `Zoom.Zoom` | winget `Zoom.Zoom` | ✅ |
| Internet | Thunderbird | `Mozilla.Thunderbird` | winget `Mozilla.Thunderbird` | ✅ |
| Internet | Tailscale | `Tailscale.Tailscale` | winget `Tailscale.Tailscale` | ✅ |
| Trabalho | Notion | `Notion.Notion` | winget `Notion.Notion` | ✅ |
| Trabalho | Notion Calendar | `Notion.NotionCalendar` | winget `Notion.NotionCalendar` | ✅ |
| Trabalho | Microsoft 365 / Office | `Microsoft.Office` | winget `Microsoft.Office` | ✅ |
| Musica | Ableton Live 12 Suite (abre sua conta Ableton pra baixar) | `ableton` | abre sua conta Ableton pra baixar (sem pacote no winget) | ✅ |
| Musica | rekordbox | `AlphaTheta.rekordbox` | winget `AlphaTheta.rekordbox` | ✅ |
| Musica | SoulseekQt | `Soulseek.SoulseekQt` | winget `Soulseek.SoulseekQt` | ✅ |
| Musica | Driver M-Audio M-Track Solo/Duo (ASIO) | `mtrack` | abre a página oficial do driver da M-Audio | ✅ |
| Midia | TIDAL | `TIDALMusicAS.TIDAL` | winget `TIDALMusicAS.TIDAL` | ✅ |
| Midia | Spotify | `Spotify.Spotify` | winget `Spotify.Spotify` | ✅ |
| Midia | VLC | `VideoLAN.VLC` | winget `VideoLAN.VLC` | ✅ |
| Midia | OBS Studio | `OBSProject.OBSStudio` | winget `OBSProject.OBSStudio` | ✅ |
| Midia | Audacity | `Audacity.Audacity` | winget `Audacity.Audacity` | ✅ |
| Midia | LMMS | `LMMS.LMMS` | winget `LMMS.LMMS` | ✅ |
| Midia | MuseScore 4 | `Musescore.Musescore` | winget `Musescore.Musescore` | ✅ |
| Midia | Muse Hub | `Muse.MuseHub` | winget `Muse.MuseHub` | ✅ |
| Jogos | Steam | `Valve.Steam` | winget `Valve.Steam` | ✅ |
| Jogos | Roblox | `Roblox.Roblox` | winget `Roblox.Roblox` | ✅ |
| Jogos | Roblox Studio | `Roblox.RobloxStudio` | winget `Roblox.RobloxStudio` | ✅ |
| Jogos | osu!lazer | `ppy.osu` | winget `ppy.osu` | ✅ |
| Jogos | League of Legends (Riot Client) | `RiotGames.LeagueOfLegends.BR` | winget `RiotGames.LeagueOfLegends.BR` | ✅ |
| Utilit. | 7-Zip | `7zip.7zip` | winget `7zip.7zip` | ✅ |
| Utilit. | WizTree | `AntibodySoftware.WizTree` | winget `AntibodySoftware.WizTree` | ✅ |
| Terminal | Starship (prompt) | `Starship.Starship` | winget `Starship.Starship` | ✅ |
| Terminal | Clink (deixa o cmd usar o Starship) | `chrisant996.Clink` | winget `chrisant996.Clink` | ✅ |
| Terminal | Prompt bonito no PowerShell e no cmd (tema, arte e fonte) | `promptwin` | baixa tema e arte, edita perfil do PowerShell, cria o .lua do Clink e troca a fonte do Windows Terminal | ✅ |
| Sistema | Hardware: detecta placa de video e confere drivers | `hardware` | só confere: placa de vídeo, driver, placa-mãe, áudio, erros de driver | ✅ |
| Sistema | WSL + Ubuntu | `wsl` | wsl --install -d Ubuntu --no-launch | ✅ |
| Sistema | Configfiles no WSL (roda o install.sh dentro do Ubuntu) | `dotfiles` | roda git clone + install.sh dentro do Ubuntu do WSL | ✅ |
| Sistema | NAS: mapear as pastas do NAS como unidades (M:, P:, B:) | `nas` | cmdkey + net use (unidades M:, P:, B:) |  |

## 10. Arquivos que ele mexe no seu PC

| Arquivo | Por quê |
|---|---|
| `%USERPROFILE%\.config\starship.toml` | tema do prompt |
| `%USERPROFILE%\.config\configfiles\art.txt` | arte de boas-vindas |
| `Documentos\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` e `Documentos\PowerShell\…` | bloco `# >>> configfiles` |
| `%LOCALAPPDATA%\clink\starship.lua` | Starship no cmd |
| `settings.json` do Windows Terminal | fonte (backup em `settings.json.bak-configfiles`) |
| `git config --global` | nome, e-mail, `autocrlf true` e `main`, só se ainda não existirem |
| Gerenciador de Credenciais | senha do NAS |

## 11. Problemas comuns

| Sintoma | Solução |
|---|---|
| `winget não encontrado` | atualize o *Instalador de Aplicativo* pela Microsoft Store |
| "execução de scripts foi desabilitada" | rode o [3](#3-prompt-bonito-no-powershell-e-no-cmd) de novo, ou `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Arte/prompt não aparecem | abra uma janela **nova**; confira `starship --version` |
| cmd sem o Starship | no cmd: `"%ProgramFiles(x86)%\clink\clink.bat" autorun install` e abra um cmd novo |
| Ícones viram quadradinhos | Windows Terminal → Configurações → Padrões → Aparência → JetBrainsMono Nerd Font |
| WSL pede reinício | reinicie, abra o Ubuntu uma vez e rode o instalador de novo |
| Item falhou no meio | rode de novo: o que já foi instalado é pulado |
