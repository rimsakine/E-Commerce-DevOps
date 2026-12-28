# Exécuter depuis la racine du dépôt avec les deux JAR déjà construits.
$ErrorActionPreference = 'Stop'
$project = 'ecom-check-' + [Guid]::NewGuid().ToString('N').Substring(0,10)
$compose = @('compose', '-p', $project, '-f', 'compose.orders-test.yaml')
$previous = @{}
foreach ($name in 'ORDER_DB_PASSWORD','PAYMENT_DB_PASSWORD','RABBITMQ_PASSWORD') {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name)
    [Environment]::SetEnvironmentVariable($name, [Guid]::NewGuid().ToString('N'))
}
try {
    docker @compose up -d --build
    if ($LASTEXITCODE) { throw 'Démarrage Compose impossible' }
    foreach ($service in 'orders','payments') {
        $port = if ($service -eq 'orders') { 8089 } else { 8085 }
        $route = if ($service -eq 'orders') { '/api/orders/customer/1' } else { '/api/payments' }
        $addr = docker @compose port $service $port
        if ($LASTEXITCODE) { throw "Port inaccessible pour $service" }
        $base = "http://$addr"
        $ready = $false
        for ($attempt = 0; $attempt -lt 90; $attempt++) {
            try {
                $health = Invoke-RestMethod "$base/actuator/health" -TimeoutSec 5
                if ($health.status -eq 'UP') { $ready = $true; break }
            } catch { }
            Start-Sleep -Seconds 2
        }
        if (!$ready) { throw "Santé de $service non validée" }
        $userId = docker @compose exec -T $service id -u
        if ($userId -ne '10001') { throw "Utilisateur inattendu pour $service" }
        $result = Invoke-WebRequest "$base$route" -UseBasicParsing -TimeoutSec 15
        if ($result.StatusCode -ne 200) { throw "Réponse inattendue pour $route" }
        "$service UP, uid=$userId, GET $route HTTP $($result.StatusCode)"
    }
    docker @compose exec -T broker rabbitmqctl list_connections user state
    if ($LASTEXITCODE) { throw 'Contrôle RabbitMQ impossible' }
} catch {
    docker @compose logs --tail 90 orders payments | Select-String 'ERROR|Caused by:' | Select-Object -Last 8
    throw
} finally {
    docker @compose down -v
    foreach ($name in $previous.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previous[$name])
    }
}
