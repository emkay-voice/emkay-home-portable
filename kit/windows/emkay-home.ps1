# Emkay Home on Windows: the house in a small Linux (WSL 2) on this PC.
#
#   Start Emkay Home.bat  ->  emkay-home.ps1 start
#   Stop Emkay Home.bat   ->  emkay-home.ps1 stop
#
# Start, the first time:
#   1. WSL: if it isn't on, Windows is asked to turn it on (an administrator
#      prompt) and the PC must restart once.
#   2. Networking: WSL is set to "mirrored" (%USERPROFILE%\.wslconfig), so the
#      house has this PC's own address and phones on the network reach it,
#      and one firewall rule lets them in on ports 80, 443 and 8500 (one more
#      administrator prompt).
#   3. A Debian of its own, "EmkayHome" (wsl --install Debian --name), with
#      systemd, named emkay-home.
#   4. Emkay Home's own installer in it – the one line on emkay.ai.
# Every start after that: the distribution is started and kept running by a
# hidden "sleep infinity", and the house's address is shown and opened.
param([ValidateSet("start", "stop")][string]$Do = "start")
# Not "Stop": Windows PowerShell 5.1 turns a program's error output into a
# terminating error then (wsl.exe writes there), and every program's result
# is checked here by its exit code anyway.
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$env:WSL_UTF8 = "1"                       # wsl.exe lists in UTF-8, not UTF-16

$Kit = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Distro = "EmkayHome"
$Log = Join-Path $env:LOCALAPPDATA "Emkay Home\emkay-home.log"
New-Item -ItemType Directory -Force -Path (Split-Path $Log) | Out-Null

# Files from a downloaded zip carry the "Mark of the Web", and Windows then
# warns about every one of them. This launcher was let through once; let the
# rest of the kit through with it.
Get-ChildItem -LiteralPath $Kit -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

# --- texts (kit\texts.txt, as the macOS and Linux launchers) -------------------
$Lang = (Get-Culture).Name.ToLower()
$Texts = @{}
foreach ($line in Get-Content -LiteralPath (Join-Path $Kit "texts.txt") -Encoding UTF8) {
    if ($line -match '^\s*#' -or $line -notmatch '\|') { continue }
    $l, $k, $t = $line -split '\|', 3
    $Texts["$l|$k"] = $t
}
function Say([string]$Key, [string]$Arg = "") {
    $short = $Lang.Split("-")[0]
    foreach ($l in @($Lang, $short, "en")) {
        if ($Texts.ContainsKey("$l|$Key")) { return $Texts["$l|$Key"].Replace("{0}", $Arg) }
    }
    return $Key
}
function Done([int]$Code = 0) {
    Write-Host ""; Read-Host (Say "close") | Out-Null; exit $Code
}
function Fail { Write-Host ""; Write-Host ("  ! " + (Say "failed" $Log)) -ForegroundColor Red; Done 1 }
function Admin([string]$Command) {
    # one administrator prompt for one command
    $p = Start-Process powershell -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
        -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", $Command
    return $p.ExitCode
}
function Wsl { & wsl.exe @args 2>&1 | Tee-Object -FilePath $Log -Append }
function Distros { (& wsl.exe --list --quiet 2>$null) -replace "`0", "" | Where-Object { $_ } | ForEach-Object { $_.Trim() } }
function Address {
    # this PC's address on the network (mirrored: the house has it too)
    $ip = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq "Up" } |
        Select-Object -First 1 | ForEach-Object { $_.IPv4Address.IPAddress }
    if (-not $ip) { $ip = "localhost" }
    return "http://$ip/"
}

$Host.UI.RawUI.WindowTitle = "Emkay Home"
Write-Host ""; Write-Host ("  " + (Say "hello")) -ForegroundColor Cyan; Write-Host ""

if ($Do -eq "stop") {
    if ((Distros) -notcontains $Distro) { Write-Host ("  " + (Say "not_here")); Done }
    & wsl.exe --terminate $Distro | Out-Null
    Write-Host ("  " + (Say "stopped")); Done
}

# 1. WSL, from the Microsoft Store (wsl --version only answers there)
function WslVersion { (& wsl.exe --version 2>&1 | Out-String) -replace "`0", "" }
$ver = WslVersion
if ($LASTEXITCODE -ne 0) {
    if ([Environment]::OSVersion.Version.Build -lt 19041) { Write-Host ("  " + (Say "wsl_old")); Done 1 }
    Add-Content -LiteralPath $Log -Value $ver
    # WSL there but broken ("Wsl/CallMsi/…", "Wsl/Service/…" – the codes are
    # the same in every language): installed again, from the web, once
    if ($ver -match 'Wsl/[A-Za-z]') {
        Write-Host ("  " + (Say "wsl_broken")); Write-Host ""
        Admin "wsl.exe --update --web-download; wsl.exe --install --no-distribution --web-download" | Out-Null
        $ver = WslVersion
        if ($LASTEXITCODE -eq 0) { Write-Host ("  " + (Say "wsl_repaired")); Done }
        Add-Content -LiteralPath $Log -Value $ver
        Write-Host ("  " + (Say "wsl_repair_failed")) -ForegroundColor Red
        Start-Process "https://github.com/microsoft/WSL/releases/latest"
        Done 1
    }
    Write-Host ("  " + (Say "wsl_off"))
    Admin "wsl.exe --install --no-distribution" | Out-Null
    Done
}

# 2. Mirrored networking, and the firewall rule (once)
$WslConfig = Join-Path $env:USERPROFILE ".wslconfig"
$conf = if (Test-Path $WslConfig) { Get-Content -LiteralPath $WslConfig -Raw } else { "" }
if ($conf -notmatch '(?m)^\s*networkingMode\s*=\s*mirrored') {
    if ($conf -match '(?m)^\s*\[wsl2\]') { $conf = $conf -replace '(?m)^(\s*\[wsl2\]\s*)$', "`$1`r`nnetworkingMode=mirrored" }
    else { $conf = $conf.TrimEnd() + "`r`n[wsl2]`r`nnetworkingMode=mirrored`r`n" }
    Set-Content -LiteralPath $WslConfig -Value $conf.TrimStart() -Encoding ASCII
    & wsl.exe --shutdown | Out-Null      # WSL reads .wslconfig when it starts
}
if (-not (Get-NetFirewallHyperVRule -Name "EmkayHome" -ErrorAction SilentlyContinue)) {
    Write-Host ("  " + (Say "net_once"))
    Admin ("New-NetFirewallHyperVRule -Name EmkayHome -DisplayName 'Emkay Home' -Direction Inbound " +
           "-VMCreatorId '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -Protocol TCP -LocalPorts 80,443,8500 -Action Allow") | Out-Null
}

# 3. The house's own Debian
if ((Distros) -notcontains $Distro) {
    Write-Host ("  " + (Say "making"))
    Wsl --install Debian --name $Distro --no-launch | Out-Null
    if ((Distros) -notcontains $Distro) { Fail }
    $wslconf = "[boot]`nsystemd=true`n[network]`nhostname=emkay-home`n[user]`ndefault=root`n"
    Wsl -d $Distro -u root -- sh -c "printf '$wslconf' > /etc/wsl.conf" | Out-Null
    & wsl.exe --terminate $Distro | Out-Null
}

# 4. Emkay Home in it, the first time (the installer shows its own progress)
& wsl.exe -d $Distro -u root -- test -f /opt/emkay-home/compose/.env
if ($LASTEXITCODE -ne 0) {
    Write-Host ("  " + (Say "setting_up")); Write-Host ""
    & wsl.exe -d $Distro -u root -- sh -c "command -v curl >/dev/null || (apt-get update -qq && apt-get install -y -qq curl ca-certificates >/dev/null)"
    & wsl.exe -d $Distro -u root -- bash -c "curl -fsSL https://emkay.ai/home.sh | bash"
    if ($LASTEXITCODE -ne 0) { Fail }
}

# Every time: keep the distribution running (WSL stops one nobody uses)
Write-Host ("  " + (Say "starting"))
$keep = Get-CimInstance Win32_Process -Filter "Name = 'wsl.exe'" |
    Where-Object { $_.CommandLine -like "*$Distro*sleep infinity*" }
if (-not $keep) {
    Start-Process wsl.exe -WindowStyle Hidden -ArgumentList "-d", $Distro, "-u", "root", "--", "sleep", "infinity"
}
& wsl.exe -d $Distro -u root -- sh -c "for i in `$(seq 1 90); do curl -fsS -o /dev/null http://127.0.0.1/api/info && exit 0; sleep 2; done; exit 1"
if ($LASTEXITCODE -ne 0) { Fail }

$url = Address
Write-Host ""; Write-Host ("  " + (Say "running")); Write-Host ""
Write-Host ("      " + $url) -ForegroundColor Cyan; Write-Host ""
Write-Host ("  " + (Say "awake")) -ForegroundColor DarkGray
Start-Process $url
Done
