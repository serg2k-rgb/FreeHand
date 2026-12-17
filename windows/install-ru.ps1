param(
    [string]$Distro = "",
    [switch]$NoStart
)

$ErrorActionPreference = "Stop"
$env:WSL_UTF8 = "1"
$root = $PSScriptRoot

function Get-WslDistros {
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(& wsl.exe -l -q 2>$null)
    } finally {
        $ErrorActionPreference = $old
    }
    return @($lines | ForEach-Object { ("$_" -replace "`0", "").Trim() } | Where-Object { $_ })
}

function Fail([string]$message) {
    Write-Host $message -ForegroundColor Red
    exit 1
}

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    Fail ("WSL не найден. Сначала установите WSL2 с Ubuntu (PowerShell от администратора): " +
        "wsl --install -d Ubuntu-24.04. Затем перезагрузите компьютер и снова запустите install-ru.cmd.")
}

$wheels = @(Get-ChildItem -LiteralPath $root -Filter "freehand_ai-*.whl" -File | Sort-Object Name -Descending)
if ($wheels.Count -eq 0) {
    Fail ("Рядом со скриптом нет файла freehand_ai-*.whl. Распакуйте архив целиком и запустите " +
        "install-ru.cmd из распакованной папки.")
}
$wheel = $wheels[0]

$names = Get-WslDistros
if ($Distro) {
    $candidates = @($Distro)
} elseif ($env:FREEHAND_WSL_DISTRO) {
    $candidates = @($env:FREEHAND_WSL_DISTRO)
} else {
    $candidates = @()
    foreach ($preferred in @("Ubuntu-24.04", "Ubuntu-22.04")) {
        if ($names -contains $preferred) { $candidates += $preferred }
    }
    foreach ($name in $names) {
        if (($candidates -notcontains $name) -and ($name -notmatch "docker")) { $candidates += $name }
    }
}
if ($candidates.Count -eq 0) {
    Fail ("Не найден дистрибутив WSL. Установите Ubuntu: в PowerShell от администратора выполните " +
        "'wsl --install -d Ubuntu-24.04', перезагрузитесь и повторите.")
}

$chosen = ""
foreach ($name in $candidates) {
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & wsl.exe -d $name -- true 2>$null
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $old
    }
    if ($code -eq 0) { $chosen = $name; break }
}
if (-not $chosen) {
    Fail ("Ни один дистрибутив WSL не запустился. Установите Ubuntu 24.04: wsl --install -d Ubuntu-24.04. " +
        "Если Ubuntu уже есть, проверьте, что она открывается командой wsl -d Ubuntu-24.04.")
}

$rootForWsl = $root -replace '\\', '/'
$old = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    # Keep the native call out of a Select-Object pipeline: in Windows PowerShell its $LASTEXITCODE becomes -1.
    $wslPaths = @(& wsl.exe -d $chosen -- wslpath -a -u $rootForWsl 2>$null)
    $code = $LASTEXITCODE
    $linuxRoot = @($wslPaths | Select-Object -First 1)
} finally {
    $ErrorActionPreference = $old
}
if ($code -ne 0 -or $linuxRoot.Count -eq 0 -or -not $linuxRoot[0]) {
    Fail ("Не удалось получить путь к папке из WSL. Распакуйте архив в локальную папку " +
        "(например, C:\FreeHand-RU) и повторите.")
}
$linuxRoot = ("$($linuxRoot[0])").Trim()
$linuxWheel = "$linuxRoot/$($wheel.Name)"
$linuxScript = "$linuxRoot/install-ru-wsl.sh"
if (-not (Test-Path -LiteralPath (Join-Path $root "install-ru-wsl.sh"))) {
    Fail "В папке нет install-ru-wsl.sh. Распакуйте архив целиком."
}

Write-Host "Устанавливаю русскую сборку Freehand в WSL «$chosen»..."
Write-Host ("(Если Freehand уже был установлен через uv, он будет заменён этой сборкой; " +
    "данные в ~/.freehand сохранятся.)")
& wsl.exe -d $chosen -- bash $linuxScript $linuxWheel
if ($LASTEXITCODE -ne 0) {
    Fail "Установка не завершилась. Проверьте интернет в WSL и повторите install-ru.cmd."
}
Write-Host "Установка завершена." -ForegroundColor Green

if ($NoStart) { exit 0 }
& (Join-Path $root "freehand-web.ps1") -Distro $chosen
if ($LASTEXITCODE -ne 0) {
    Fail ("Freehand установлен, но веб-интерфейс не запустился. Попробуйте freehand-web.cmd " +
        "или откройте терминал Ubuntu и выполните 'freehand web'.")
}
