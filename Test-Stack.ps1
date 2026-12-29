$ErrorActionPreference = 'Stop'
$services = @(docker compose config --services)
$healthy = @(docker compose ps --status running --format '{{.Service}} {{.Health}}')
foreach ($service in $services) {
    if ("$service healthy" -notin $healthy) { throw "$service indisponible" }
}
"$($services.Count) services healthy"
$address = docker compose port frontend 8080
if ($address -notmatch '^127\.0\.0\.1:\d+$') { throw 'Adresse locale inattendue' }
$url = "http://$address"
$index = (Invoke-WebRequest $url -UseBasicParsing).Content
if ($index -notmatch 'src="(main[^"]*\.js)"') { throw 'Bundle Angular absent' }
$bundle = Invoke-WebRequest "$url/$($Matches[1])" -UseBasicParsing
if ($bundle.Headers['Content-Type'] -notmatch 'javascript') { throw 'Mauvais type de bundle' }
"Angular OK $url"
foreach ($path in 'products','categories','carts','orders/customer/1','payments') {
    $response = Invoke-WebRequest "$url/api/$path" -UseBasicParsing -TimeoutSec 25
    if ($response.Headers['Content-Type'] -notmatch 'json') { throw "API invalide $path" }
    "GET /api/$path $($response.StatusCode)"
}
try {
    $null = Invoke-WebRequest "$url/api/auth/me" -UseBasicParsing
    throw 'Acces anonyme inattendu'
} catch {
    if ([int]$_.Exception.Response.StatusCode -ne 401) { throw }
    'GET /api/auth/me 401 OK'
}
docker compose exec -T broker rabbitmqctl list_connections user state
if ($LASTEXITCODE) { throw 'RabbitMQ indisponible' }
$expected = 'AUTH','PAYMENT','CART','PRODUCT','ORDER','GATEWAY','NOTIFICATION'
for ($i=0; $i -lt 18; $i++) {
    $apps = docker compose exec -T discovery wget -qO- --header='Accept: application/json' http://127.0.0.1:8761/eureka/apps | ConvertFrom-Json
    $up = @($apps.applications.application | Where-Object { $_.instance.status -contains 'UP' } | ForEach-Object { $_.name })
    $missing = @($expected | Where-Object { "$_-SERVICE" -notin $up })
    if (!$missing.Count) { break }
    Start-Sleep -Seconds 5
}
if ($missing.Count) { throw "Eureka indisponible pour $missing" }
"Eureka UP $up"
