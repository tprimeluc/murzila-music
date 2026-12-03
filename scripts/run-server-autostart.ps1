$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

# Task Scheduler не всегда подхватывает пользовательские переменные из реестра —
# читаем их явно, чтобы SMTP и админские токены были доступны серверу.
$registry = Get-ItemProperty -Path 'HKCU:\Environment' -ErrorAction SilentlyContinue
if ($registry) {
    foreach ($name in @(
        'SMTP_HOST', 'SMTP_PORT', 'SMTP_USER', 'SMTP_PASSWORD', 'SMTP_FROM', 'SMTP_SSL',
        'MURZILA_SERVER_URL', 'MURZILA_BIND_URL', 'MURZILA_BOT_KEY',
        'MURZILA_DB', 'MURZILA_CLOUD_DIR',
        'MURZILA_ADMIN_TOKEN', 'MURZILA_ALLOW_TEST_PAYMENTS', 'MURZILA_SELF_REFUND',
        'MURZILA_ADMIN_EMAIL', 'YOOKASSA_SHOP_ID', 'YOOKASSA_SECRET_KEY',
        'GITHUB_CLIENT_ID', 'GITHUB_CLIENT_SECRET', 'GITHUB_REDIRECT_URI',
        'GOOGLE_CLIENT_ID', 'GOOGLE_CLIENT_SECRET', 'GOOGLE_REDIRECT_URI',
        'MURZILA_RECOGNIZE_PROVIDER', 'MURZILA_RECOGNIZE_KEY'
    )) {
        if ($null -ne $registry.PSObject.Properties[$name]) {
            [Environment]::SetEnvironmentVariable($name, [string]$registry.$name, 'Process')
        }
    }
}

# Постоянное хранилище на отдельном диске — данные не теряются при перезапуске.
$data = 'D:\timoh\murzila-data'
if (-not (Test-Path $data)) { New-Item -ItemType Directory -Path $data -Force | Out-Null }
if (-not (Test-Path (Join-Path $data 'Cloud'))) { New-Item -ItemType Directory -Path (Join-Path $data 'Cloud') -Force | Out-Null }
[Environment]::SetEnvironmentVariable('MURZILA_DB', (Join-Path $data 'server.db'), 'Process')
[Environment]::SetEnvironmentVariable('MURZILA_CLOUD_DIR', (Join-Path $data 'Cloud'), 'Process')

Set-Location $root
& (Join-Path $PSScriptRoot 'start-server.ps1')