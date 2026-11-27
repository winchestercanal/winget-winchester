# ==========================================================================
#  WinGet 1.30 - atualizar e ativar a selecao interativa de pacotes
#  Canal WINchester
#
#  O que este script faz:
#   1. Confere a versao do WinGet e, se for anterior a 1.30.310, oferece
#      atualizar (precisa do PowerShell como administrador).
#   2. Faz backup do settings.json do WinGet.
#   3. Acrescenta "interactivePackageSelection" sem apagar o que ja existe.
#   4. Pergunta se voce quer o WinGet em portugues (output.locale = pt-BR).
#
#  Ele nao envia nada para a internet, so altera o settings.json do WinGet.
# ==========================================================================

& {
    $ErrorActionPreference = 'Stop'
    $alvo = [version]'1.30.310'

    function Get-WingetVersion {
        try {
            $saida = (winget --version) 2>$null
            if ($saida -match '(\d+\.\d+\.\d+)') { return [version]$Matches[1] }
        } catch { }
        return $null
    }

    function Test-Admin {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        (New-Object Security.Principal.WindowsPrincipal $id).IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator)
    }

    Write-Host ''
    Write-Host '=== WinGet 1.30 - Canal WINchester ===' -ForegroundColor Cyan

    # ---------- 1. Versao ----------
    $atual = Get-WingetVersion
    if ($atual) { Write-Host "Versao atual do WinGet: $atual" }
    else        { Write-Host 'WinGet nao encontrado.' -ForegroundColor Yellow }

    if (-not $atual -or $atual -lt $alvo) {
        Write-Host "A selecao interativa precisa do WinGet $alvo ou mais novo." -ForegroundColor Yellow
        $r = Read-Host 'Atualizar agora? (S/N)'
        if ($r -match '^[sS]') {
            if (-not (Test-Admin)) {
                Write-Host 'Para atualizar, abra o PowerShell como ADMINISTRADOR e rode o comando de novo.' -ForegroundColor Red
                return
            }
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            if (-not (Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction SilentlyContinue)) {
                Install-PackageProvider -Name NuGet -Force | Out-Null
            }
            Write-Host 'Instalando o modulo Microsoft.WinGet.Client...'
            Install-Module Microsoft.WinGet.Client -Repository PSGallery -Force -AllowClobber
            Import-Module Microsoft.WinGet.Client -Force
            Write-Host "Instalando o WinGet $alvo..."
            Repair-WinGetPackageManager -Version $alvo.ToString() -IncludePreRelease -AllUsers -Force
            $atual = Get-WingetVersion
            Write-Host "Versao agora: $atual" -ForegroundColor Green
        } else {
            Write-Host 'Ok, vou so ajustar o settings.json. A opcao so passa a funcionar na 1.30.310+.' -ForegroundColor Yellow
        }
    }

    # ---------- 2. Backup ----------
    $pasta = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState'
    $arquivo = Join-Path $pasta 'settings.json'
    if (-not (Test-Path $pasta)) { New-Item -ItemType Directory -Path $pasta -Force | Out-Null }

    $texto = ''
    if (Test-Path $arquivo) {
        $backup = "$arquivo.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $arquivo $backup
        Write-Host "Backup criado: $backup" -ForegroundColor DarkGray
        $texto = [IO.File]::ReadAllText($arquivo)
    }

    # ---------- 3. Ler o JSON (aceita comentarios e virgula sobrando) ----------
    $limpo = $texto -replace '(?m)^\s*//.*$', ''           # linhas de comentario //
    $limpo = [regex]::Replace($limpo, '/\*[\s\S]*?\*/', '')  # comentarios /* */
    $limpo = $limpo -replace ',(\s*[}\]])', '$1'            # virgula antes de } ou ]

    if ($limpo.Trim()) {
        try { $cfg = $limpo | ConvertFrom-Json }
        catch {
            Write-Host 'O settings.json atual tem um erro e nao consegui ler. Nada foi alterado.' -ForegroundColor Red
            Write-Host 'Abra com "winget settings" e confira, ou apague o arquivo para recomecar.'
            return
        }
    } else {
        $cfg = New-Object PSObject
    }

    function Set-Prop($obj, $nome, $valor) {
        if ($obj.PSObject.Properties[$nome]) { $obj.$nome = $valor }
        else { $obj | Add-Member -NotePropertyName $nome -NotePropertyValue $valor }
    }

    if (-not $cfg.PSObject.Properties['$schema']) {
        Set-Prop $cfg '$schema' 'https://aka.ms/winget-settings.schema.json'
    }

    # experimentalFeatures.interactivePackageSelection = true
    if (-not $cfg.PSObject.Properties['experimentalFeatures']) {
        Set-Prop $cfg 'experimentalFeatures' (New-Object PSObject)
    }
    Set-Prop $cfg.experimentalFeatures 'interactivePackageSelection' $true

    # ---------- 4. Idioma ----------
    $r = Read-Host 'Deixar as mensagens do WinGet em portugues (pt-BR)? (S/N)'
    if ($r -match '^[sS]') {
        if (-not $cfg.PSObject.Properties['output']) { Set-Prop $cfg 'output' (New-Object PSObject) }
        Set-Prop $cfg.output 'locale' 'pt-BR'
    }

    # ---------- Salvar (UTF-8 sem BOM) ----------
    $json = $cfg | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($arquivo, $json, (New-Object Text.UTF8Encoding $false))

    Write-Host ''
    Write-Host 'Pronto! settings.json atualizado.' -ForegroundColor Green
    Write-Host 'Confira com:  winget features   (interactivePackageSelection deve estar Enabled)'
    Write-Host 'Obs.: comentarios que existiam no arquivo ficam so no backup.' -ForegroundColor DarkGray
}
