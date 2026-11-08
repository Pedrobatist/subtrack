# Instala o Flutter (versao estavel) em C:\flutter e adiciona-o ao PATH do utilizador.
$ErrorActionPreference = 'Stop'
Start-Transcript -Path (Join-Path $PSScriptRoot 'log_instalacao.txt') -Force | Out-Null
try {
$destino = 'C:\flutter'

Write-Host '==== Instalador do Flutter (SubTrack) ====' -ForegroundColor Cyan

# 1. Git (o Flutter precisa dele)
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host 'Git nao encontrado. A instalar com o winget...' -ForegroundColor Yellow
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
} else {
    Write-Host 'Git ja instalado.' -ForegroundColor Green
}

# 2. Descarregar o Flutter
if (Test-Path "$destino\bin\flutter.bat") {
    Write-Host "Flutter ja existe em $destino." -ForegroundColor Green
} else {
    Write-Host 'A obter a versao estavel mais recente...'
    $base = 'https://storage.googleapis.com/flutter_infra_release/releases'
    $info = Invoke-RestMethod "$base/releases_windows.json"
    $hash = $info.current_release.stable
    $rel  = $info.releases | Where-Object { $_.hash -eq $hash } | Select-Object -First 1
    $url  = "$base/$($rel.archive)"
    $zip  = Join-Path $env:TEMP 'flutter_sdk.zip'
    Write-Host "A descarregar Flutter $($rel.version) (cerca de 1 GB, pode demorar)..."
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest $url -OutFile $zip
    Write-Host 'A extrair para C:\ ...'
    Expand-Archive $zip -DestinationPath 'C:\' -Force
    Remove-Item $zip
}

# 3. PATH do utilizador
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath -notlike "*$destino\bin*") {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$destino\bin", 'User')
    Write-Host 'Flutter adicionado ao PATH.' -ForegroundColor Green
}
$env:Path += ";$destino\bin"

# 4. Primeira execucao
flutter config --no-analytics
flutter --version
flutter doctor

Write-Host ''
Write-Host 'Concluido! Agora corra o preparar_e_correr.bat.' -ForegroundColor Cyan
Write-Host 'INSTALACAO_CONCLUIDA'
} catch {
Write-Host "ERRO_INSTALACAO: $_"
} finally { Stop-Transcript | Out-Null }
