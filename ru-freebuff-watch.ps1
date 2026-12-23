# ru-freebuff-watch.ps1
# Сторож перевода: проверяет app.asar Freebuff Desktop.
# Если обновление Freebuff сбросило перевод, запускает ru-freebuff.ps1.
#
#   -InstallTask  — добавить задачу планировщика Windows (каждые 3 минуты)
#   -RemoveTask   — удалить задачу

param(
    [switch]$InstallTask,
    [switch]$RemoveTask
)

$ErrorActionPreference = 'Stop'
$taskName = 'ru-freebuff-autoupdate'
$watchPath = $PSCommandPath
$mainScript = Join-Path $PSScriptRoot 'ru-freebuff.ps1'

if ($InstallTask) {
    if (-not (Test-Path -LiteralPath $mainScript)) {
        Write-Host "Не найден рядом файл ru-freebuff.ps1" -ForegroundColor Red
        exit 1
    }
    $tr = 'powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $watchPath + '"'
    & schtasks.exe /Create /F /SC MINUTE /MO 3 /TN $taskName /TR $tr | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Автоповтор включён: задача '$taskName' проверяет перевод каждые 3 минуты." -ForegroundColor Green
        Write-Host "После обновления Freebuff перевод вернётся сам в течение ~3 минут."
        exit 0
    }
    Write-Host "Не удалось создать задачу планировщика." -ForegroundColor Red
    exit 1
}

if ($RemoveTask) {
    & schtasks.exe /Delete /TN $taskName /F | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Автоповтор выключен: задача '$taskName' удалена." -ForegroundColor Green
        exit 0
    }
    Write-Host "Задача '$taskName' не найдена или не удалена." -ForegroundColor Yellow
    exit 0
}

# --- Обычный режим: разовая проверка ---
$resources = Join-Path $env:LOCALAPPDATA 'Programs\@codebufffreebuff-desktop\resources'
$asar = Join-Path $resources 'app.asar'
if (-not (Test-Path -LiteralPath $asar)) { exit 0 }

$latin1 = [System.Text.Encoding]::GetEncoding(28591)
$marker = '/* ru-freebuff: web-translator v2 */'

function Test-Patched {
    $bytes = [System.IO.File]::ReadAllBytes($asar)
    return $latin1.GetString($bytes).Contains($marker)
}

if (Test-Patched) { exit 0 }

$fi = Get-Item -LiteralPath $asar
$key = "$($fi.Length):$($fi.LastWriteTimeUtc.Ticks)"
$logDir = Join-Path $env:APPDATA 'Freebuff\logs'
$statePath = Join-Path $logDir 'ru-freebuff-watch.state'
if (Test-Path -LiteralPath $statePath) {
    $old = Get-Content -LiteralPath $statePath -Raw -ErrorAction SilentlyContinue
    if ($old -and $old.Trim() -eq $key) { exit 0 }
}
if (-not (Test-Path -LiteralPath $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}
$log = Join-Path $logDir 'ru-freebuff-auto.log'
$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$out = ''
try {
    $out = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $mainScript 2>&1 | Out-String)
} catch {
    $out = "ошибка запуска: $($_.Exception.Message)"
}
$ok = $false
try { $ok = Test-Patched } catch { }
[System.IO.File]::WriteAllText($statePath, $key, (New-Object System.Text.UTF8Encoding($false)))
$result = if ($ok) { 'перевод применён' } else { 'перевод НЕ применён (подробности выше)' }
Add-Content -LiteralPath $log -Value ("[$stamp] перевод сброшен обновлением — запускаю ru-freebuff.ps1`r`n" + $out + "результат: $result`r`n") -Encoding UTF8

# Не даём логу расти бесконечно: оставляем последние ~100 КБ.
try {
    $li = Get-Item -LiteralPath $log
    if ($li.Length -gt 200000) {
        $all = [System.IO.File]::ReadAllText($log, [System.Text.Encoding]::UTF8)
        [System.IO.File]::WriteAllText($log, $all.Substring($all.Length - 100000), (New-Object System.Text.UTF8Encoding($false)))
    }
} catch { }
exit 0
