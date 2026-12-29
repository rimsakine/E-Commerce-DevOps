# Lancer depuis la racine du dépôt. Ne jamais écraser les identifiants des volumes existants.
$ErrorActionPreference = 'Stop'
if (Test-Path .env) { throw 'Le fichier .env existe deja. Conserver ses secrets.' }
git check-ignore -q .env
if ($LASTEXITCODE -ne 0) { throw 'Verifier .gitignore avant de continuer.' }
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $lines = foreach ($name in 'POSTGRES_PASSWORD','AUTH_DB_PASSWORD','PRODUCT_DB_PASSWORD','ORDER_DB_PASSWORD','PAYMENT_DB_PASSWORD','CART_DB_PASSWORD','NOTIFICATION_DB_PASSWORD','RABBITMQ_PASSWORD','JWT_SECRET','AUTH_INTERNAL_TOKEN') {
        $bytes = New-Object byte[] 32
        $rng.GetBytes($bytes)
        "$name=$([Convert]::ToBase64String($bytes))"
    }
    $lines | Out-File -FilePath .env -NoClobber -Encoding ascii
} finally { $rng.Dispose() }
