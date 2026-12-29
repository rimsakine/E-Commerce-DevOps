# Windows PowerShell 5.1 ou PowerShell 7. Git, Maven, Java 17, Node et Docker Desktop.
param([switch]$Rebuild)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (!(Test-Path .env)) { & ./init-docker.ps1 }
docker compose config --quiet
if ($LASTEXITCODE) { throw 'Configuration Compose incorrecte' }

foreach ($name in 'Config','Discovery','Gateway','Auth','Cart','Product','Order','Payment','Notification') {
    Push-Location "$name-service/$name-service"
    try {
        if ($Rebuild -or !(Test-Path 'target/*-service-*.jar')) {
            mvn.cmd -B clean package
            if ($LASTEXITCODE) { throw "Echec Maven $name" }
        }
    } finally { Pop-Location }
}
if ($Rebuild -or !(Test-Path 'frontend/dist/novastore-auth/browser/index.html')) {
    Push-Location frontend
    try {
        npm.cmd ci --no-audit --no-fund
        if ($LASTEXITCODE) { throw 'Installation npm impossible' }
        npm.cmd run build
        if ($LASTEXITCODE) { throw 'Compilation Angular impossible' }
    } finally { Pop-Location }
}
docker compose --parallel 2 up -d --build --wait --wait-timeout 900
if ($LASTEXITCODE) { throw 'Verifier docker compose ps -a et docker compose logs' }
& ./Test-Stack.ps1
