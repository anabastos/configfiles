# Instalador do Windows: programas via winget, WSL com os configfiles e NAS.
# Rode pelo INSTALAR.cmd (duplo clique). Pode rodar de novo: o que ja estiver instalado e pulado.
#
#   instalar.ps1            menu pra escolher
#   instalar.ps1 -Tudo      instala tudo que vem marcado
#   instalar.ps1 -Lista     so mostra os itens
#   instalar.ps1 -Somente "Git.Git,wsl,dotfiles"   so esses (Id do winget ou acao), sem menu

param([switch]$Tudo, [switch]$Lista, [string]$Somente)

$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$RepoUrl = 'https://github.com/anabastos/configfiles'

# ---------- itens ----------
# Tipo: winget (Id) ou especial (Acao). Padrao: marcado no menu.
$itens = @(
  # Desenvolvimento
  @{ Cat='Dev';       Nome='Git';                        Id='Git.Git';                                Padrao=$true }
  @{ Cat='Dev';       Nome='VS Code';                    Id='Microsoft.VisualStudioCode';             Padrao=$true }
  @{ Cat='Dev';       Nome='Visual Studio 2026 Community'; Id='Microsoft.VisualStudio.Community';     Padrao=$true }
  @{ Cat='Dev';       Nome='.NET 10 SDK';                Id='Microsoft.DotNet.SDK.10';                Padrao=$true }
  @{ Cat='Dev';       Nome='nvm-windows + Node.js LTS';  Id='CoreyButler.NVMforWindows'; Depois='nvm'; Padrao=$true }
  @{ Cat='Dev';       Nome='Node.js LTS avulso (so se NAO usar o nvm)'; Id='OpenJS.NodeJS.LTS';       Padrao=$false }
  @{ Cat='Dev';       Nome='Bun';                        Id='Oven-sh.Bun';                            Padrao=$true }
  @{ Cat='Dev';       Nome='Python 3.14';                Id='Python.Python.3.14';                     Padrao=$true }
  @{ Cat='Dev';       Nome='uv (gerenciador de Python)'; Id='astral-sh.uv';                           Padrao=$true }
  @{ Cat='Dev';       Nome='Rust (rustup)';              Id='Rustlang.Rustup';                        Padrao=$true }
  @{ Cat='Dev';       Nome='Java (Oracle JRE)';          Id='Oracle.JavaRuntimeEnvironment';          Padrao=$true }
  @{ Cat='Dev';       Nome='Google Cloud SDK (gcloud)';  Id='Google.CloudSDK';                        Padrao=$true }
  @{ Cat='Dev';       Nome='Docker Desktop';             Id='Docker.DockerDesktop';                   Padrao=$true }
  @{ Cat='Dev';       Nome='Postman';                    Id='Postman.Postman';                        Padrao=$true }
  @{ Cat='Dev';       Nome='Beekeeper Studio';           Id='beekeeper-studio.beekeeper-studio';      Padrao=$true }
  @{ Cat='Dev';       Nome='Fonte JetBrainsMono Nerd Font (icones do prompt)'; Id='DEVCOM.JetBrainsMonoNerdFont'; Padrao=$true }
  @{ Cat='Dev';       Nome='Claude Code';                Id='Anthropic.ClaudeCode';                   Padrao=$true }
  @{ Cat='Dev';       Nome='CLIs de IA: Codex e Copilot (npm)'; Acao='ai';                            Padrao=$true }
  # Internet e comunicacao
  @{ Cat='Internet';  Nome='Claude (app)';               Id='Anthropic.Claude';                       Padrao=$true }
  @{ Cat='Internet';  Nome='Dia (navegador; abre a pagina de download)'; Acao='dia';                  Padrao=$true }
  @{ Cat='Internet';  Nome='Google Chrome';              Id='Google.Chrome';                          Padrao=$true }
  @{ Cat='Internet';  Nome='Discord';                    Id='Discord.Discord';                        Padrao=$true }
  @{ Cat='Internet';  Nome='Telegram';                   Id='Telegram.TelegramDesktop';               Padrao=$true }
  @{ Cat='Internet';  Nome='Zoom';                       Id='Zoom.Zoom';                              Padrao=$true }
  @{ Cat='Internet';  Nome='Thunderbird';                Id='Mozilla.Thunderbird';                    Padrao=$true }
  @{ Cat='Internet';  Nome='Tailscale';                  Id='Tailscale.Tailscale';                    Padrao=$true }
  # Trabalho
  @{ Cat='Trabalho';  Nome='Notion';                     Id='Notion.Notion';                          Padrao=$true }
  @{ Cat='Trabalho';  Nome='Notion Calendar';            Id='Notion.NotionCalendar';                  Padrao=$true }
  @{ Cat='Trabalho';  Nome='Microsoft 365 / Office';     Id='Microsoft.Office';                       Padrao=$true }
  # Musica e DJ
  @{ Cat='Musica';    Nome='Ableton Live 12 Suite (abre sua conta Ableton pra baixar)'; Acao='ableton'; Padrao=$true }
  @{ Cat='Musica';    Nome='rekordbox';                  Id='AlphaTheta.rekordbox';                   Padrao=$true }
  @{ Cat='Musica';    Nome='SoulseekQt';                 Id='Soulseek.SoulseekQt';                    Padrao=$true }
  @{ Cat='Musica';    Nome='Driver M-Audio M-Track Solo/Duo (ASIO)'; Acao='mtrack';                  Padrao=$true }
  @{ Cat='Musica';    Nome='Driver da controladora Pioneer DDJ (ASIO)'; Acao='ddj';                  Padrao=$true }
  # Musica e midia
  @{ Cat='Midia';     Nome='TIDAL';                      Id='TIDALMusicAS.TIDAL';                     Padrao=$true }
  @{ Cat='Midia';     Nome='Spotify';                    Id='Spotify.Spotify';                        Padrao=$true }
  @{ Cat='Midia';     Nome='VLC';                        Id='VideoLAN.VLC';                           Padrao=$true }
  @{ Cat='Midia';     Nome='OBS Studio';                 Id='OBSProject.OBSStudio';                   Padrao=$true }
  @{ Cat='Midia';     Nome='Audacity';                   Id='Audacity.Audacity';                      Padrao=$true }
  @{ Cat='Midia';     Nome='LMMS';                       Id='LMMS.LMMS';                              Padrao=$true }
  @{ Cat='Midia';     Nome='MuseScore 4';                Id='MuseScore.MuseScore';                    Padrao=$true }
  @{ Cat='Midia';     Nome='Muse Hub';                   Id='Muse.MuseHub';                           Padrao=$true }
  # Jogos
  @{ Cat='Jogos';     Nome='Steam';                      Id='Valve.Steam';                            Padrao=$true }
  @{ Cat='Jogos';     Nome='Roblox';                     Id='Roblox.Roblox';                          Padrao=$true }
  @{ Cat='Jogos';     Nome='Roblox Studio';              Id='Roblox.RobloxStudio';                    Padrao=$true }
  @{ Cat='Jogos';     Nome='osu!lazer';                  Id='ppy.osu';                                Padrao=$true }
  @{ Cat='Jogos';     Nome='League of Legends (Riot Client)'; Id='RiotGames.LeagueOfLegends.BR';      Padrao=$true }
  # Utilitarios
  @{ Cat='Utilit.';   Nome='7-Zip';                      Id='7zip.7zip';                              Padrao=$true }
  @{ Cat='Utilit.';   Nome='WizTree';                    Id='AntibodySoftware.WizTree';               Padrao=$true }
  # Especiais
  @{ Cat='Sistema';   Nome='Hardware: detecta placa de video e confere drivers'; Acao='hardware';    Padrao=$true }
  @{ Cat='Sistema';   Nome='WSL + Ubuntu';               Acao='wsl';                                  Padrao=$true }
  @{ Cat='Sistema';   Nome='Configfiles no WSL (roda o install.sh dentro do Ubuntu)'; Acao='dotfiles'; Padrao=$true }
  @{ Cat='Sistema';   Nome='NAS: mapear as pastas do NAS como unidades (M:, P:, B:)'; Acao='nas';      Padrao=$false }
)

function Show-Lista {
  for ($i = 0; $i -lt $itens.Count; $i++) {
    "{0,3}  {1,-9} {2}" -f ($i + 1), $itens[$i].Cat, $itens[$i].Nome
  }
}
if ($Lista) { Show-Lista; exit 0 }

# ---------- menu ----------
$sel = @($itens | ForEach-Object { [bool]$_.Padrao })

function Read-Numeros($texto) {
  $nums = @()
  foreach ($parte in ($texto -split '[ ,]+' | Where-Object { $_ })) {
    if ($parte -match '^(\d+)-(\d+)$') { $nums += [int]$Matches[1]..[int]$Matches[2] }
    elseif ($parte -match '^\d+$') { $nums += [int]$parte }
  }
  $nums | Where-Object { $_ -ge 1 -and $_ -le $itens.Count }
}

if ($Somente) {
  $quero = $Somente -split '[,; ]+' | Where-Object { $_ }
  for ($i = 0; $i -lt $itens.Count; $i++) {
    $sel[$i] = ($quero -contains $itens[$i].Id) -or ($quero -contains $itens[$i].Acao)
  }
  $desconhecidos = $quero | Where-Object { $q = $_; -not ($itens | Where-Object { $_.Id -eq $q -or $_.Acao -eq $q }) }
  if ($desconhecidos) { Write-Host "Ignorando itens desconhecidos: $($desconhecidos -join ', ')" -ForegroundColor Yellow }
} elseif (-not $Tudo) {
  # Menu com setas: rosa no seletor, estrela verde nos marcados, nome em ciano, categoria em amarelo
  $cur = 0
  $temTecla = $true
  try { [void][Console]::KeyAvailable } catch { $temTecla = $false }
  while ($true) {
    Clear-Host
    Write-Host ""
    Write-Host "   * .* " -ForegroundColor Magenta -NoNewline
    Write-Host "configfiles" -ForegroundColor White -NoNewline
    Write-Host " *. *" -ForegroundColor Magenta
    Write-Host "   " -NoNewline
    Write-Host " ana " -ForegroundColor Black -BackgroundColor Green -NoNewline
    Write-Host " windows " -ForegroundColor White -BackgroundColor DarkCyan -NoNewline
    Write-Host " *." -ForegroundColor Yellow
    $catAnterior = ''
    for ($i = 0; $i -lt $itens.Count; $i++) {
      if ($itens[$i].Cat -ne $catAnterior) {
        Write-Host ""
        Write-Host ("   * {0} *" -f $itens[$i].Cat) -ForegroundColor Yellow
        $catAnterior = $itens[$i].Cat
      }
      # so a linha do cursor ganha fundo (alguns terminais nao informam a cor de fundo padrao)
      $bg = if ($i -eq $cur) { @{ BackgroundColor = 'DarkGray' } } else { @{} }
      if ($i -eq $cur) { Write-Host " > " -ForegroundColor Magenta @bg -NoNewline } else { Write-Host "   " -NoNewline }
      if ($sel[$i]) { Write-Host ([char]0x2605 + " ") -ForegroundColor Green @bg -NoNewline }
      else { Write-Host ([char]0x2606 + " ") -ForegroundColor DarkGray @bg -NoNewline }
      $corNome = if ($sel[$i]) { 'Cyan' } else { 'Gray' }
      Write-Host ("{0,3} {1}" -f ($i + 1), $itens[$i].Nome) -ForegroundColor $corNome @bg
    }
    Write-Host ""
    if ($temTecla) {
      Write-Host "   setas" -ForegroundColor Magenta -NoNewline; Write-Host " mover  " -ForegroundColor DarkGray -NoNewline
      Write-Host "espaco" -ForegroundColor Magenta -NoNewline; Write-Host " marcar  " -ForegroundColor DarkGray -NoNewline
      Write-Host "a" -ForegroundColor Magenta -NoNewline; Write-Host " todos  " -ForegroundColor DarkGray -NoNewline
      Write-Host "n" -ForegroundColor Magenta -NoNewline; Write-Host " nenhum  " -ForegroundColor DarkGray -NoNewline
      Write-Host "c" -ForegroundColor Magenta -NoNewline; Write-Host " categoria  " -ForegroundColor DarkGray -NoNewline
      Write-Host "enter" -ForegroundColor Green -NoNewline; Write-Host " instalar  " -ForegroundColor DarkGray -NoNewline
      Write-Host "q" -ForegroundColor Magenta -NoNewline; Write-Host " sair" -ForegroundColor DarkGray
      $k = [Console]::ReadKey($true)
      switch ($k.Key) {
        'UpArrow'   { $cur = ($cur - 1 + $itens.Count) % $itens.Count }
        'DownArrow' { $cur = ($cur + 1) % $itens.Count }
        'Spacebar'  { $sel[$cur] = -not $sel[$cur] }
        'Enter'     { break }
        'A'         { for ($i = 0; $i -lt $sel.Count; $i++) { $sel[$i] = $true } }
        'N'         { for ($i = 0; $i -lt $sel.Count; $i++) { $sel[$i] = $false } }
        'C'         {
          $idx = @(0..($itens.Count - 1) | Where-Object { $itens[$_].Cat -eq $itens[$cur].Cat })
          $todas = -not ($idx | Where-Object { -not $sel[$_] })
          foreach ($i in $idx) { $sel[$i] = -not $todas }
        }
        'Q'         { exit 0 }
      }
      if ($k.Key -eq 'Enter') { break }
    } else {
      # Console sem teclas (ex.: saida redirecionada): numeros como antes
      Write-Host "   Numeros marcam/desmarcam (ex: 3 5 10-14) | nome da categoria | a | n | Enter instala | q sai" -ForegroundColor DarkGray
      $r = Read-Host "   >"
      if ($r -eq '') { break }
      switch -Regex ($r) {
        '^q$' { exit 0 }
        '^a$' { for ($i = 0; $i -lt $sel.Count; $i++) { $sel[$i] = $true } }
        '^n$' { for ($i = 0; $i -lt $sel.Count; $i++) { $sel[$i] = $false } }
        '^[A-Za-z].+' {
          $idx = @(0..($itens.Count - 1) | Where-Object { $itens[$_].Cat -like "$r*" })
          $todas = -not ($idx | Where-Object { -not $sel[$_] })
          foreach ($i in $idx) { $sel[$i] = -not $todas }
        }
        default { foreach ($n in (Read-Numeros $r)) { $sel[$n - 1] = -not $sel[$n - 1] } }
      }
    }
  }
}

$escolhidos = @(for ($i = 0; $i -lt $itens.Count; $i++) { if ($sel[$i]) { $itens[$i] } })
if (-not $escolhidos.Count) { Write-Host "Nada marcado."; exit 0 }

# ---------- instalacao ----------
$falhas = @()
function Update-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

$apps = @($escolhidos | Where-Object { $_.Id })
if ($apps.Count) {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget nao encontrado. Abra a Microsoft Store, atualize o 'Instalador de Aplicativo' e rode de novo." -ForegroundColor Red
    pause; exit 1
  }
  foreach ($a in $apps) {
    Write-Host ("`n  " + [char]0x2605 + " $($a.Nome) *.") -ForegroundColor Magenta
    # Ja instalado? Pula.
    winget list --id $a.Id -e --accept-source-agreements *> $null
    if ($LASTEXITCODE -eq 0) {
      Write-Host "    ja instalado, pulando" -ForegroundColor Green
    } else {
      winget install --id $a.Id -e --silent --accept-package-agreements --accept-source-agreements
      # -1978335189 = ja instalado; -1978335135 = ja instalado (versao mais nova)
      if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189 -and $LASTEXITCODE -ne -1978335135) { $falhas += $a.Nome; continue }
    }
    if ($a.Depois -eq 'nvm') {
      # nvm-windows: instala o Node LTS e deixa ele ativo
      Update-Path
      $env:NVM_HOME = [Environment]::GetEnvironmentVariable('NVM_HOME', 'User')
      if (-not $env:NVM_HOME) { $env:NVM_HOME = [Environment]::GetEnvironmentVariable('NVM_HOME', 'Machine') }
      if (Get-Command nvm -ErrorAction SilentlyContinue) {
        $temLts = (nvm list) -match '\d+\.\d+\.\d+'
        if (-not $temLts) { nvm install lts } else { Write-Host "  Node ja instalado pelo nvm" -ForegroundColor Green }
        nvm use lts   # o Windows pode pedir permissao de administrador aqui
        Update-Path
      } else {
        $falhas += 'Node LTS (feche e abra o instalador de novo pro nvm aparecer)'
      }
    }
  }
}

foreach ($e in ($escolhidos | Where-Object { $_.Acao })) {
  Write-Host ("`n  " + [char]0x2605 + " $($e.Nome) *.") -ForegroundColor Magenta
  switch ($e.Acao) {

    'ai' {
      Update-Path
      if (Get-Command npm -ErrorAction SilentlyContinue) {
        $faltam = @('@openai/codex', '@github/copilot') | Where-Object { -not (npm ls -g --depth=0 $_ 2>$null | Select-String ([regex]::Escape($_))) }
        if ($faltam) {
          npm install -g @faltam
          if ($LASTEXITCODE -ne 0) { $falhas += 'CLIs de IA' }
        } else { Write-Host "  ja instalados" -ForegroundColor Green }
      } else { $falhas += 'CLIs de IA (marque o nvm/Node.js e rode de novo)' }
    }

    'hardware' {
      # ---- Placa de video ----
      $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notmatch 'Basic Display|Remote|Virtual|Parsec|Meta' })
      if (-not $gpus) { Write-Host "    Nao achei placa de video." -ForegroundColor Yellow }
      foreach ($g in $gpus) {
        $dias = if ($g.DriverDate) { [int]((Get-Date) - $g.DriverDate).TotalDays } else { -1 }
        Write-Host ("    " + [char]0x2726 + " ") -ForegroundColor Green -NoNewline
        Write-Host $g.Name -ForegroundColor Cyan -NoNewline
        Write-Host ("  driver {0}" -f $g.DriverVersion) -ForegroundColor Gray -NoNewline
        if ($dias -ge 0) {
          $cor = if ($dias -gt 180) { 'Yellow' } else { 'Green' }
          Write-Host (" de {0:dd/MM/yyyy} ({1} dias)" -f $g.DriverDate, $dias) -ForegroundColor $cor
        } else { Write-Host "" }
        $velho = $dias -gt 180

        switch -Regex ($g.Name) {
          'NVIDIA|GeForce|RTX|GTX|Quadro' {
            $nvApp = "$env:ProgramFiles\NVIDIA Corporation\NVIDIA app\CEF\NVIDIA app.exe"
            if (Test-Path $nvApp) {
              Write-Host "      NVIDIA app instalado: abrindo pra checar drivers (aba Drivers)." -ForegroundColor Gray
              Start-Process $nvApp
            } else {
              Write-Host "      Abrindo a pagina do NVIDIA app (instala e atualiza os drivers da GeForce)." -ForegroundColor Yellow
              Start-Process 'https://www.nvidia.com/en-us/software/nvidia-app/'
            }
          }
          'AMD|Radeon' {
            $amd = "$env:ProgramFiles\AMD\CNext\CNext\RadeonSoftware.exe"
            if (Test-Path $amd) {
              if ($velho) { Write-Host "      Driver com mais de 6 meses: abrindo o AMD Adrenalin, va em Drivers e Software > Verificar atualizacoes." -ForegroundColor Yellow }
              else { Write-Host "      AMD Adrenalin instalado; o driver parece em dia." -ForegroundColor Green }
              if ($velho) { Start-Process $amd }
            } else {
              Write-Host "      Abrindo a pagina de drivers da AMD (o Auto-Detect escolhe o certo)." -ForegroundColor Yellow
              Start-Process 'https://www.amd.com/en/support/download/drivers.html'
            }
          }
          'Intel' {
            winget list --id Intel.IntelDriverAndSupportAssistant -e --accept-source-agreements *> $null
            if ($LASTEXITCODE -ne 0) {
              Write-Host "      Instalando o Intel Driver & Support Assistant (procura drivers Intel)." -ForegroundColor Gray
              winget install --id Intel.IntelDriverAndSupportAssistant -e --silent --accept-package-agreements --accept-source-agreements
            } else { Write-Host "      Intel Driver & Support Assistant ja instalado: ele avisa quando tem driver novo." -ForegroundColor Green }
          }
        }
      }

      # ---- Placa-mae ----
      $mb = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue
      if ($mb) {
        Write-Host ("    " + [char]0x2726 + " ") -ForegroundColor Green -NoNewline
        Write-Host ("Placa-mae: {0} {1}" -f $mb.Manufacturer, $mb.Product) -ForegroundColor Cyan
      }

      # ---- Dispositivos de audio (interface, controladora DJ, Push...) ----
      $audio = @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match 'M-Audio|M-Track|Pioneer|DDJ|AlphaTheta|Ableton|Push|Focusrite|Scarlett|Behringer|Akai|Novation|Arturia|Native Instruments|Roland|Yamaha|Universal Audio|PreSonus|Steinberg' } |
        Sort-Object Name -Unique)
      foreach ($d in $audio) {
        $okDriver = $d.ConfigManagerErrorCode -eq 0
        Write-Host ("    " + [char]0x266A + " ") -ForegroundColor Magenta -NoNewline
        Write-Host $d.Name -ForegroundColor Cyan -NoNewline
        if ($okDriver) { Write-Host "  driver ok" -ForegroundColor Green }
        else { Write-Host "  SEM DRIVER ou com erro: instale o driver do fabricante" -ForegroundColor Red }
      }

      # ---- Qualquer dispositivo com problema de driver ----
      $problemas = @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue |
        Where-Object { $_.ConfigManagerErrorCode -ne 0 -and $_.Name })
      if ($problemas) {
        Write-Host "    Dispositivos com problema de driver:" -ForegroundColor Yellow
        $problemas | Sort-Object Name -Unique | ForEach-Object { Write-Host "      x $($_.Name)" -ForegroundColor Red }
        Write-Host "    Abrindo o Windows Update > Atualizacoes opcionais, onde costumam aparecer esses drivers." -ForegroundColor Yellow
        Start-Process 'ms-settings:windowsupdate-optionalupdates'
      } else {
        Write-Host ("    " + [char]0x2605 + " nenhum dispositivo com problema de driver") -ForegroundColor Green
      }
    }

    'ableton' {
      $live = Get-ChildItem "$env:ProgramData\Ableton" -Filter 'Ableton Live*.exe' -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($live) {
        Write-Host "    ja instalado: $($live.BaseName)" -ForegroundColor Green
      } else {
        Write-Host "    O Ableton nao tem pacote no winget. Abrindo sua conta:" -ForegroundColor Yellow
        Write-Host "    entre, va em Licenses & Packs, escolha Live 12 Suite + Windows e clique em Download." -ForegroundColor Yellow
        Start-Process 'https://www.ableton.com/en/account/'
      }
    }

    'mtrack' {
      $instalado = (Test-Path "$env:ProgramFiles\M-Audio\M-Track Solo and Duo") -or
                   (Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'M-Track' -and $_.ConfigManagerErrorCode -eq 0 })
      if ($instalado) {
        Write-Host "    driver ja instalado" -ForegroundColor Green
      } else {
        Write-Host "    Abrindo a pagina oficial do driver (baixe e instale ANTES de ligar a M-Track no USB)." -ForegroundColor Yellow
        Start-Process 'https://m-audio.com/support/download/drivers/m-track-solo-and-duo-windows-driver-v1.0.3'
      }
    }

    'ddj' {
      # Descobre o modelo pela controladora ligada no USB; sem ela, usa a DDJ-FLX6
      $dev = Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'DDJ-?[A-Z0-9]+' } | Select-Object -First 1
      $modelo = if ($dev -and $dev.Name -match '(DDJ-?[A-Z0-9]+)') { $Matches[1] -replace '^DDJ(?!-)', 'DDJ-' } else { 'DDJ-FLX6' }
      if ($dev -and $dev.ConfigManagerErrorCode -eq 0) {
        Write-Host "    $modelo conectada e com driver ok" -ForegroundColor Green
      } else {
        if (-not $dev) { Write-Host "    Nenhuma controladora ligada agora; usando $modelo." -ForegroundColor Gray }
        Write-Host "    Abrindo a pagina de software da $modelo na Pioneer DJ: baixe o driver para Windows." -ForegroundColor Yellow
        Start-Process ("https://www.pioneerdj.com/pt-br/support/software-information/archive/{0}/" -f $modelo.ToLower())
      }
    }

    'dia' {
      Write-Host "  O Dia ainda nao tem pacote oficial no winget; abrindo a pagina de download (precisa do Windows 11)." -ForegroundColor Yellow
      Start-Process 'https://www.diabrowser.com/'
    }

    'wsl' {
      $distros = (wsl.exe -l -q 2>$null) -replace "`0", '' | Where-Object { $_ }
      if ($distros -match 'Ubuntu') {
        Write-Host "  Ubuntu ja instalado no WSL. Atualizando o WSL..." -ForegroundColor Green
        wsl.exe --update
      } else {
        wsl.exe --install -d Ubuntu --no-launch
        if ($LASTEXITCODE -ne 0) { $falhas += 'WSL (rode o INSTALAR.cmd como administrador)' }
        else {
          $script:precisaReiniciar = $true
          Write-Host "  Depois de reiniciar, abra o 'Ubuntu' no menu Iniciar pra criar seu usuario." -ForegroundColor Yellow
        }
      }
    }

    'dotfiles' {
      if ($script:precisaReiniciar) {
        Write-Host "  O WSL acabou de ser instalado: reinicie, abra o Ubuntu uma vez e rode este instalador de novo so com este item." -ForegroundColor Yellow
        $falhas += 'Configfiles no WSL (falta reiniciar)'
      } else {
        $cmd = "command -v git >/dev/null || { sudo apt-get update && sudo apt-get install -y git; }; " +
               "if [ -d ~/configfiles/.git ]; then git -C ~/configfiles pull --ff-only; else git clone $RepoUrl ~/configfiles; fi && ~/configfiles/install.sh"
        wsl.exe -d Ubuntu -- bash -lc $cmd
        if ($LASTEXITCODE -ne 0) { $falhas += 'Configfiles no WSL (veja a mensagem acima)' }
        Write-Host "`n  Dica: no Windows Terminal, use a fonte 'JetBrainsMono Nerd Font' no perfil do Ubuntu" -ForegroundColor Yellow
        Write-Host "  (Configuracoes > Ubuntu > Aparencia > Tipo de fonte) pros icones do prompt aparecerem." -ForegroundColor Yellow
      }
    }

    'nas' {
      $nasHost = Read-Host "  Endereco do NAS (IP da rede, nome na rede ou nome no Tailscale)"
      if (-not $nasHost) { $falhas += 'NAS (sem endereco)'; break }
      $nasUser = Read-Host "  Usuario do NAS [$env:USERNAME]"
      if (-not $nasUser) { $nasUser = $env:USERNAME }
      $mapa = [ordered]@{ 'sharedmusic' = 'M'; 'projects' = 'P'; 'backup' = 'B' }
      Write-Host "  Pastas: $(($mapa.GetEnumerator() | ForEach-Object { "$($_.Key) -> $($_.Value):" }) -join ', ')"
      if ((Read-Host "  Usar essas letras? [S/n]") -match '^[nN]') {
        foreach ($k in @($mapa.Keys)) {
          $l = Read-Host "  Letra pra '$k' (vazio = nao mapear)"
          $mapa[$k] = $l.TrimEnd(':').ToUpper()
        }
      }
      # Guarda a senha no Gerenciador de Credenciais do Windows (o cmdkey pergunta a senha)
      Write-Host "  Digite a senha do NAS (fica no Gerenciador de Credenciais do Windows):"
      cmdkey /add:$nasHost /user:$nasUser /pass
      foreach ($k in $mapa.Keys) {
        $letra = $mapa[$k]
        if (-not $letra) { continue }
        $atual = Get-PSDrive -Name $letra -ErrorAction SilentlyContinue
        if ($atual) {
          if ($atual.DisplayRoot -eq "\\$nasHost\$k") { Write-Host "  $k ja esta em ${letra}:" -ForegroundColor Green }
          else { Write-Host "  ${letra}: ja esta em uso, pulando $k" -ForegroundColor Yellow }
          continue
        }
        net use "${letra}:" "\\$nasHost\$k" /persistent:yes
        if ($LASTEXITCODE -eq 0) { Write-Host "  $k -> ${letra}:" -ForegroundColor Green } else { $falhas += "NAS: $k" }
      }
    }
  }
}

Write-Host ""
if ($falhas.Count) {
  Write-Host "   * quase la *" -ForegroundColor Yellow
  $falhas | ForEach-Object { Write-Host "   x $_" -ForegroundColor Red }
  Write-Host "   rode de novo depois de resolver: o que ja foi instalado e pulado" -ForegroundColor DarkGray
} else {
  Write-Host ("   " + [char]0x2605 + " .* pronto! *. " + [char]0x2605) -ForegroundColor Green
}
if ($script:precisaReiniciar) { Write-Host "`n   Reinicie o computador pra terminar de instalar o WSL." -ForegroundColor Yellow }
