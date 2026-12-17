param(
    [string]$Distro = ""
)

$ErrorActionPreference = "Stop"
$env:WSL_UTF8 = "1"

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

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    Write-Host ("WSL не найден. Установите WSL2 и Ubuntu: в PowerShell от администратора выполните " +
        "'wsl --install -d Ubuntu-24.04'.") -ForegroundColor Red
    exit 1
}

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
    Write-Host "Не найден дистрибутив WSL. Установите Ubuntu: 'wsl --install -d Ubuntu-24.04'." -ForegroundColor Red
    exit 1
}

$last = ""
foreach ($name in $candidates) {
    # No double quotes and no inherited PATH: Windows PowerShell strips the quotes and WSL's appended Windows PATH
    # has spaces, which breaks this inline command.
    $bash = 'PATH=$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; ' +
        'if command -v freehand >/dev/null 2>&1; then exec freehand web --background; fi; echo NO_FREEHAND'
    $output = @(& wsl.exe -d $name -- bash -lc $bash 2>&1)
    $line = @($output | Where-Object { "$_" -match '"url"' } | Select-Object -First 1)
    if ($line.Count -gt 0) {
        $data = ("$($line[0])").Trim() | ConvertFrom-Json
        Start-Process $data.url
        Write-Host "Freehand $($data.version) запущен: $($data.url)"
        if ($data.stale) {
            Write-Host ("Старая сборка ещё завершает активную задачу; " +
                "новая займёт её место после завершения.") -ForegroundColor Yellow
        }
        Write-Host ("Адрес доступен только на этом компьютере. Без открытой вкладки сервер " +
            "засыпает примерно через 10 минут.")
        exit 0
    }
    $last = ($output -join "`n")
}

Write-Host "Не удалось запустить Freehand." -ForegroundColor Red
if ($last -and ($last -notmatch "NO_FREEHAND")) { Write-Host $last }
Write-Host "Проверьте, что сборка установлена в Ubuntu командой install-ru.cmd."
Write-Host "Если в WSL несколько дистрибутивов, укажите нужный: .\freehand-web.ps1 -Distro Ubuntu-24.04"
exit 1
