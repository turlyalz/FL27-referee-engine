# Installs or removes Referee Engine. Run Install.cmd or Uninstall.cmd.
param(
    [string]$GameDir,
    [switch]$Uninstall,
    [switch]$SkipExeCheck   # for testing only
)
$ErrorActionPreference = "Stop"
$Supported = @(
    "EF263E8533D7BF1470C7E67B33A3CCDB5B31114BDF57EA47C3CB75B6A09642D1",
    "64382330CC98F0231DAC69D4E977B1113A3B0AA244614A65B99415A36542A2C0")
$Module = "referee_engine.lua"

function Stop-WithMessage([string]$Text) { Write-Host "`n$Text" -ForegroundColor Red; exit 1 }

if (-not $GameDir) {
    $GameDir = Read-Host "Game folder (the one with FL_2027.exe)"
}
$GameDir = $GameDir.Trim().Trim('"')
if (-not $GameDir) { Stop-WithMessage "No game folder given." }
$Exe = Join-Path $GameDir "FL_2027.exe"
$Sider = Join-Path $GameDir "SiderAddons"
$Ini = Join-Path $Sider "sider.ini"
if (-not (Test-Path -LiteralPath $Exe)) { Stop-WithMessage "FL_2027.exe not found in $GameDir" }
if (-not (Test-Path -LiteralPath $Ini)) { Stop-WithMessage "SiderAddons\sider.ini not found. Install Sider first." }
if (Get-Process -Name "FL_2027", "sider" -ErrorAction SilentlyContinue) { Stop-WithMessage "Close the game and Sider, then run this again." }

# Latin-1 keeps every byte of sider.ini as it was, apart from the lines changed here.
$Encoding = [System.Text.Encoding]::GetEncoding(28591)
$Original = [System.IO.File]::ReadAllText($Ini, $Encoding)
$NewLine = if ($Original.Contains("`r`n")) { "`r`n" } else { "`n" }
$Lines = New-Object System.Collections.Generic.List[string]
$Lines.AddRange([string[]]($Original -split "`r?`n"))
$ModuleLine = '^\s*lua\.module\s*=\s*"' + [regex]::Escape($Module) + '"'

function Find-Line([string]$Pattern) {
    for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -match $Pattern) { return $i } }
    return -1
}

function Save-Ini {
    $text = $Lines -join $NewLine
    if ($text -ceq $Original) { return }
    $backup = "$Ini.before-referee-engine-" + (Get-Date -Format "yyyyMMdd-HHmmss-fff")
    Copy-Item -LiteralPath $Ini -Destination $backup
    [System.IO.File]::WriteAllText($Ini, $text, $Encoding)
    Write-Host "sider.ini updated. Old copy: $backup"
}

if ($Uninstall) {
    while (($i = Find-Line $ModuleLine) -ge 0) { $Lines.RemoveAt($i) }
    Save-Ini
    Write-Host "Referee Engine is switched off. Your settings were kept." -ForegroundColor Green
    exit 0
}

if (-not $SkipExeCheck -and $Supported -notcontains (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash) {
    Stop-WithMessage "This FL_2027.exe is not a supported build. Nothing was changed. See README.txt."
}

$Source = Join-Path $PSScriptRoot "SiderAddons"
$SourceLua = Join-Path $Source "modules\$Module"
$SourceConfig = Join-Path $Source "referee_engine\config.ini"
if (-not ((Test-Path -LiteralPath $SourceLua) -and (Test-Path -LiteralPath $SourceConfig))) {
    Stop-WithMessage "Files are missing. Extract the whole zip, then run Install.cmd."
}

New-Item -ItemType Directory -Force (Join-Path $Sider "modules"), (Join-Path $Sider "referee_engine") | Out-Null
$TargetLua = Join-Path $Sider "modules\$Module"
if ([System.IO.Path]::GetFullPath($SourceLua) -ne [System.IO.Path]::GetFullPath($TargetLua)) {
    if (Test-Path -LiteralPath $TargetLua) { Copy-Item -LiteralPath $TargetLua -Destination "$TargetLua.bak" -Force }
    Copy-Item -LiteralPath $SourceLua -Destination $TargetLua -Force
}
$TargetConfig = Join-Path $Sider "referee_engine\config.ini"
if (Test-Path -LiteralPath $TargetConfig) { Write-Host "Keeping your existing settings." }
else { Copy-Item -LiteralPath $SourceConfig -Destination $TargetConfig }

foreach ($key in "lua.enabled", "luajit.ext.enabled", "overlay.enabled") {
    $pattern = "^\s*" + [regex]::Escape($key) + "\s*="
    $found = $false
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match $pattern) { $Lines[$i] = $Lines[$i] -replace "=\s*[^\s;#]*", "= 1"; $found = $true }
    }
    if (-not $found) {
        $section = Find-Line "^\s*\[sider\]"
        if ($section -lt 0) { Stop-WithMessage "sider.ini has no [sider] section; it was not changed." }
        $Lines.Insert($section + 1, "$key = 1")
    }
}
if ((Find-Line $ModuleLine) -lt 0) {
    $last = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -match "^\s*lua\.module\s*=") { $last = $i } }
    $entry = 'lua.module = "' + $Module + '"'
    if ($last -ge 0) { $Lines.Insert($last + 1, $entry) } else { $Lines.Add($entry) }
}
Save-Ini
Write-Host "Referee Engine installed. Start Sider, then the game." -ForegroundColor Green
