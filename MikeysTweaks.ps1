# ============================================================
#  MIKEY'S TWEAKS  |  Auto-Update Launcher
#  Compile THIS file to EXE — distribute it once, never again.
#  The launcher always downloads and runs the latest version
#  of MikeysTweaks.ps1 from GitHub automatically.
#
#  SETUP: Replace the URL below with your own GitHub raw URL.
# ============================================================

#Requires -RunAsAdministrator

$Host.UI.RawUI.WindowTitle = "Mikey's Tweaks — Loading..."
$Host.UI.RawUI.BackgroundColor = "Black"
Clear-Host

# ════════════════════════════════════════════════════════════
#  !! REPLACE THIS URL WITH YOUR GITHUB RAW URL !!
#  Example:
#  https://raw.githubusercontent.com/YOURNAME/mikeys-tweaks/main/MikeysTweaks.ps1
# ════════════════════════════════════════════════════════════
$scriptUrl = "https://raw.githubusercontent.com/fewnrl/mikeys-tweaks/refs/heads/main/MikeysTweaks.ps1"

# ════════════════════════════════════════════════════════════
#  BANNER
# ════════════════════════════════════════════════════════════
Write-Host ""
Write-Host "  ███╗   ███╗██╗██╗  ██╗███████╗██╗   ██╗███████╗" -ForegroundColor Cyan
Write-Host "  ████╗ ████║██║██║ ██╔╝██╔════╝╚██╗ ██╔╝██╔════╝" -ForegroundColor Cyan
Write-Host "  ██╔████╔██║██║█████╔╝ █████╗   ╚████╔╝ ███████╗" -ForegroundColor Blue
Write-Host "  ██║╚██╔╝██║██║██╔═██╗ ██╔══╝    ╚██╔╝  ╚════██║" -ForegroundColor Blue
Write-Host "  ██║ ╚═╝ ██║██║██║  ██╗███████╗   ██║   ███████║" -ForegroundColor DarkBlue
Write-Host "  ╚═╝     ╚═╝╚═╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚══════╝" -ForegroundColor DarkBlue
Write-Host ""
Write-Host "  ████████╗██╗    ██╗███████╗ █████╗ ██╗  ██╗███████╗" -ForegroundColor Cyan
Write-Host "  ╚══██╔══╝██║    ██║██╔════╝██╔══██╗██║ ██╔╝██╔════╝" -ForegroundColor Cyan
Write-Host "     ██║   ██║ █╗ ██║█████╗  ███████║█████╔╝ ███████╗" -ForegroundColor Blue
Write-Host "     ██║   ██║███╗██║██╔══╝  ██╔══██║██╔═██╗ ╚════██║" -ForegroundColor Blue
Write-Host "     ██║   ╚███╔███╔╝███████╗██║  ██║██║  ██╗███████║" -ForegroundColor DarkBlue
Write-Host "     ╚═╝    ╚══╝╚══╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝" -ForegroundColor DarkBlue
Write-Host ""
Write-Host "         PowerShell Optimizer  |  Windows 10 and 11" -ForegroundColor White
Write-Host "         Run as Administrator for full effect" -ForegroundColor DarkGray
Write-Host ""

# ════════════════════════════════════════════════════════════
#  ADMIN CHECK
# ════════════════════════════════════════════════════════════
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]"Administrator")
if (-not $isAdmin) {
    Write-Host "  [X]  Must be run as Administrator." -ForegroundColor Red
    Write-Host "  [!!] Right-click and select Run as Administrator." -ForegroundColor Yellow
    Write-Host ""
    Read-Host "  Press Enter to exit"
    exit 1
}

# ════════════════════════════════════════════════════════════
#  AUTO-UPDATE: Download latest script from GitHub
# ════════════════════════════════════════════════════════════
$localScript = "$env:TEMP\MikeysTweaks_Latest.ps1"

Write-Host "  [i]  Checking for latest version..." -ForegroundColor DarkCyan

try {
    # Force fresh download, bypass any cache
    $webClient = New-Object System.Net.WebClient
    $webClient.Headers.Add("Cache-Control", "no-cache")
    $webClient.Headers.Add("Pragma", "no-cache")
    $webClient.DownloadFile($scriptUrl, $localScript)

    Write-Host "  [OK] Latest version downloaded successfully." -ForegroundColor Green
    Write-Host "  [OK] Launching Mikey's Tweaks..." -ForegroundColor Green
    Start-Sleep -Seconds 1

} catch {
    # If download fails (no internet), fall back to last cached version
    Write-Host "  [!!] Could not reach GitHub. Checking for cached version..." -ForegroundColor Yellow

    if (Test-Path $localScript) {
        Write-Host "  [OK] Cached version found. Launching offline..." -ForegroundColor Green
        Start-Sleep -Seconds 1
    } else {
        Write-Host ""
        Write-Host "  [X]  No internet connection and no cached version found." -ForegroundColor Red
        Write-Host "  [!!] Please connect to the internet and try again." -ForegroundColor Yellow
        Write-Host ""
        Read-Host "  Press Enter to exit"
        exit 1
    }
}

# ════════════════════════════════════════════════════════════
#  LAUNCH THE DOWNLOADED SCRIPT
# ════════════════════════════════════════════════════════════
Clear-Host
Start-Process powershell.exe -ArgumentList "-NoExit -ExecutionPolicy Bypass -File `"$localScript`"" -Verb RunAs -Wait
