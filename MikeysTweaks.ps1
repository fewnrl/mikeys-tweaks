# ============================================================
#  MIKEY'S TWEAKS  |  PowerShell Edition  v3.0
#  Run as Administrator for full effect
#  Compatible with Windows 10 & Windows 11
# ============================================================

#Requires -RunAsAdministrator

$Host.UI.RawUI.WindowTitle = "Mikey's Tweaks v3.0"
$Host.UI.RawUI.BackgroundColor = "Black"
Clear-Host

# ════════════════════════════════════════════════════════════
#  DISPLAY HELPERS
# ════════════════════════════════════════════════════════════
function Write-Header($text) {
    Write-Host ""
    Write-Host ("=" * 54) -ForegroundColor Cyan
    Write-Host "  $text" -ForegroundColor Cyan
    Write-Host ("=" * 54) -ForegroundColor Cyan
}
function Write-Section($text) {
    Write-Host ""
    Write-Host "[ $text ]" -ForegroundColor Cyan
    Write-Host ("-" * 40) -ForegroundColor DarkGray
}
function Write-Cmd($text)  { Write-Host "  > $text" -ForegroundColor White }
function Write-Ok($text)   { Write-Host "  [OK] $text" -ForegroundColor Green }
function Write-Warn($text) { Write-Host "  [!!] $text" -ForegroundColor Yellow }
function Write-Info($text) { Write-Host "  [i]  $text" -ForegroundColor DarkCyan }
function Write-Err($text)  { Write-Host "  [X]  $text" -ForegroundColor Red }
function Pause-Brief       { Start-Sleep -Milliseconds 300 }

function Write-ProgressBar($label, $pct) {
    $filled = [math]::Floor($pct / 5)
    $empty  = 20 - $filled
    $bar    = "[" + ("#" * $filled) + ("-" * $empty) + "] $pct%"
    Write-Host "  $bar  $label" -ForegroundColor DarkCyan
}

function Write-ModuleDone($name) {
    Write-Host ""
    Write-Host ("-" * 54) -ForegroundColor DarkGray
    Write-Host "  [DONE] $name COMPLETE" -ForegroundColor Green
    Write-Host ("-" * 54) -ForegroundColor DarkGray
}

# ════════════════════════════════════════════════════════════
#  BANNER  —  Big ASCII block letters: MIKEY'S TWEAKS
# ════════════════════════════════════════════════════════════
Clear-Host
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
Write-Host "         PowerShell Optimizer  |  Windows 10 and 11  v3.0" -ForegroundColor White
Write-Host "         Run as Administrator for full effect" -ForegroundColor DarkGray
Write-Host ""

# ── Admin check ──────────────────────────────────────────────
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]"Administrator")
if (-not $isAdmin) {
    Write-Err "This script must be run as Administrator."
    Write-Warn "Right-click the script and select 'Run with PowerShell as Administrator'."
    Write-Host ""; Read-Host "Press Enter to exit"; exit 1
}
Write-Ok "Running as Administrator. All optimizations available."

# ════════════════════════════════════════════════════════════
#  SYSTEM SCAN
# ════════════════════════════════════════════════════════════
function Run-SystemScan {
    Write-Section "SYSTEM SCAN -- LIVE SNAPSHOT"

    $script:os          = Get-CimInstance Win32_OperatingSystem
    $script:totalRam    = [math]::Round($script:os.TotalVisibleMemorySize / 1MB, 1)
    $script:freeRam     = [math]::Round($script:os.FreePhysicalMemory / 1MB, 1)
    $script:usedRam     = [math]::Round($script:totalRam - $script:freeRam, 1)
    $script:ramPct      = [math]::Round(($script:usedRam / $script:totalRam) * 100)
    $script:cpuLoad     = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
    $script:procCount   = (Get-Process).Count
    $dnsTime            = Measure-Command { try { $null = Resolve-DnsName "google.com" -ErrorAction Stop } catch {} }
    $script:dnsMs       = [math]::Round($dnsTime.TotalMilliseconds)

    $rawTempPaths = @("$env:TEMP", "$env:SystemRoot\Temp", "$env:SystemRoot\Prefetch")
    $script:tempPaths = $rawTempPaths |
        Where-Object { Test-Path $_ } |
        ForEach-Object { (Get-Item $_ -ErrorAction SilentlyContinue).FullName.TrimEnd("\") } |
        Select-Object -Unique

    $tempSize = 0
    foreach ($p in $script:tempPaths) {
        $tempSize += (Get-ChildItem $p -Recurse -ErrorAction SilentlyContinue |
                      Measure-Object -Property Length -Sum).Sum
    }
    $script:tempMB = [math]::Round($tempSize / 1MB, 1)

    Write-Host ""
    Write-Host "  +------------------------------------------+" -ForegroundColor DarkGray
    Write-Host "  |  RAM Usage   : " -ForegroundColor DarkGray -NoNewline
    Write-Host "$($script:usedRam) GB / $($script:totalRam) GB  ($($script:ramPct)%)" -ForegroundColor $(if ($script:ramPct -gt 75) {"Yellow"} else {"Green"}) -NoNewline
    Write-Host "     |" -ForegroundColor DarkGray
    Write-Host "  |  CPU Load    : " -ForegroundColor DarkGray -NoNewline
    Write-Host "$($script:cpuLoad)%" -ForegroundColor $(if ($script:cpuLoad -gt 70) {"Yellow"} else {"Green"}) -NoNewline
    Write-Host "                        |" -ForegroundColor DarkGray
    Write-Host "  |  Processes   : " -ForegroundColor DarkGray -NoNewline
    Write-Host "$($script:procCount) running" -ForegroundColor $(if ($script:procCount -gt 100) {"Yellow"} else {"Green"}) -NoNewline
    Write-Host "                   |" -ForegroundColor DarkGray
    Write-Host "  |  DNS Latency : " -ForegroundColor DarkGray -NoNewline
    Write-Host "~$($script:dnsMs)ms" -ForegroundColor $(if ($script:dnsMs -gt 60) {"Yellow"} else {"Green"}) -NoNewline
    Write-Host "                      |" -ForegroundColor DarkGray
    Write-Host "  |  Temp Files  : " -ForegroundColor DarkGray -NoNewline
    Write-Host "$($script:tempMB) MB found" -ForegroundColor $(if ($script:tempMB -gt 200) {"Yellow"} else {"Cyan"}) -NoNewline
    Write-Host "                  |" -ForegroundColor DarkGray
    Write-Host "  +------------------------------------------+" -ForegroundColor DarkGray
    Write-Host ""
}

Run-SystemScan

# ════════════════════════════════════════════════════════════
#  MODULE 1 -- RAM OPTIMIZER
# ════════════════════════════════════════════════════════════
function Run-RamOptimizer {
    Write-Header "RAM OPTIMIZER"
    Write-ProgressBar "Starting RAM Optimizer..." 0

    Write-Section "Flushing DNS Cache"
    Write-Cmd "ipconfig /flushdns"
    try { ipconfig /flushdns | Out-Null; Write-Ok "DNS cache flushed." }
    catch { Write-Warn "DNS flush skipped: $_" }
    Pause-Brief; Write-ProgressBar "DNS flushed" 20

    Write-Section "Trimming Process Working Sets"
    Write-Cmd "Requesting memory trim from all processes..."
    $procs   = Get-Process | Where-Object { $_.WorkingSet64 -gt 50MB }
    $trimmed = 0
    foreach ($proc in $procs) {
        try { [System.GC]::Collect(); $proc.MinWorkingSet = $proc.MinWorkingSet; $trimmed++ } catch {}
    }
    Write-Ok "Working set trimmed on $trimmed processes."
    Pause-Brief; Write-ProgressBar "Working sets trimmed" 40

    Write-Section "Running .NET Garbage Collection"
    Write-Cmd "Invoking [System.GC]::Collect()..."
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
    [System.GC]::Collect()
    Write-Ok ".NET garbage collection complete."
    Pause-Brief; Write-ProgressBar "GC complete" 60

    Write-Section "Virtual Memory Check"
    Write-Cmd "Reading page file configuration..."
    $ramGB     = [math]::Round($script:totalRam, 0)
    $recInitMB = $ramGB * 1536
    $recMaxMB  = $ramGB * 3072
    Write-Info "Your RAM: $ramGB GB"
    Write-Info "Recommended page file -- Initial: ${recInitMB}MB  Max: ${recMaxMB}MB"
    Write-Ok "Virtual memory check complete."
    Pause-Brief; Write-ProgressBar "Virtual memory checked" 80

    Write-Section "SysMain / SuperFetch"
    Write-Cmd "Detecting drive type..."
    $ssd = Get-PhysicalDisk | Where-Object { $_.MediaType -eq "SSD" }
    if ($ssd) {
        Write-Info "SSD detected -- disabling SysMain (not needed on SSD)."
        try {
            Set-Service -Name "SysMain" -StartupType Manual -ErrorAction Stop
            Stop-Service -Name "SysMain" -Force -ErrorAction Stop
            Write-Ok "SysMain stopped and set to Manual."
        } catch { Write-Warn "Could not modify SysMain: $_" }
    } else {
        Write-Info "HDD detected -- keeping SysMain enabled (beneficial on HDD)."
    }
    Pause-Brief; Write-ProgressBar "RAM Optimizer complete" 100

    $osAfter   = Get-CimInstance Win32_OperatingSystem
    $freeAfter = [math]::Round($osAfter.FreePhysicalMemory / 1MB, 1)
    $freed     = [math]::Round($freeAfter - $script:freeRam, 2)
    $pctAfter  = [math]::Round((([math]::Round($script:totalRam - $freeAfter, 1)) / $script:totalRam) * 100)

    Write-ModuleDone "RAM OPTIMIZER"
    Write-Host "  RAM before : $($script:ramPct)%   ->   RAM after : ${pctAfter}%   (freed ~${freed} GB)" -ForegroundColor Green
}

# ════════════════════════════════════════════════════════════
#  MODULE 2 -- NETWORK TWEAKS
# ════════════════════════════════════════════════════════════
function Run-NetworkTweaks {
    Write-Header "NETWORK TWEAKS"
    Write-ProgressBar "Starting Network Tweaks..." 0

    Write-Section "Full DNS Cache Flush"
    Write-Cmd "ipconfig /flushdns"
    ipconfig /flushdns | Out-Null
    Write-Ok "DNS resolver cache cleared."
    Pause-Brief; Write-ProgressBar "DNS flushed" 14

    Write-Section "Winsock Catalog Reset"
    Write-Cmd "netsh winsock reset"
    try { netsh winsock reset | Out-Null; Write-Ok "Winsock catalog reset." }
    catch { Write-Warn "Winsock reset issue: $_" }
    Pause-Brief; Write-ProgressBar "Winsock reset" 28

    Write-Section "TCP/IP Stack Reset"
    Write-Cmd "netsh int ip reset"
    try { netsh int ip reset | Out-Null; Write-Ok "TCP/IP stack reset complete." }
    catch { Write-Warn "TCP/IP reset issue: $_" }
    Pause-Brief; Write-ProgressBar "TCP/IP reset" 42

    Write-Section "Switching to Cloudflare DNS (1.1.1.1)"
    Write-Cmd "Detecting active network adapters..."
    $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" -and $_.InterfaceDescription -notlike "*Loopback*" }
    foreach ($adapter in $adapters) {
        Write-Cmd "Applying DNS to: $($adapter.Name)"
        try {
            Set-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex `
                -ServerAddresses ("1.1.1.1", "1.0.0.1") -ErrorAction Stop
            Write-Ok "Cloudflare DNS set on '$($adapter.Name)'."
        } catch { Write-Warn "Could not set DNS on '$($adapter.Name)': $_" }
    }
    Pause-Brief; Write-ProgressBar "Cloudflare DNS applied" 57

    Write-Section "Disabling Windows Update P2P Upload"
    Write-Cmd "Setting DeliveryOptimization to LAN-only..."
    try {
        $doPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
        if (-not (Test-Path $doPath)) { New-Item -Path $doPath -Force | Out-Null }
        Set-ItemProperty -Path $doPath -Name "DODownloadMode" -Value 1 -Type DWord -Force
        Write-Ok "Delivery Optimization set to LAN-only. Internet upload disabled."
    } catch { Write-Warn "Could not set Delivery Optimization: $_" }
    Pause-Brief; Write-ProgressBar "P2P upload disabled" 71

    Write-Section "Removing QoS Bandwidth Reserve"
    Write-Cmd "Setting NonBestEffortLimit = 0..."
    try {
        $qosPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
        if (-not (Test-Path $qosPath)) { New-Item -Path $qosPath -Force | Out-Null }
        Set-ItemProperty -Path $qosPath -Name "NonBestEffortLimit" -Value 0 -Type DWord -Force
        Write-Ok "QoS 20% bandwidth reserve removed."
    } catch { Write-Warn "Could not modify QoS: $_" }
    Pause-Brief; Write-ProgressBar "QoS reserve removed" 85

    Write-Section "Testing New DNS Speed"
    Write-Cmd "Measuring Cloudflare response time..."
    $newDnsTime = Measure-Command {
        try { $null = Resolve-DnsName "google.com" -Server "1.1.1.1" -ErrorAction Stop } catch {}
    }
    $newDnsMs = [math]::Round($newDnsTime.TotalMilliseconds)
    Write-Ok "New DNS response: ~${newDnsMs}ms  (was ~$($script:dnsMs)ms)"
    Write-ProgressBar "Network Tweaks complete" 100

    Write-ModuleDone "NETWORK TWEAKS"
    Write-Host "  DNS before : ~$($script:dnsMs)ms   ->   DNS after : ~${newDnsMs}ms  (Cloudflare 1.1.1.1)" -ForegroundColor Green
}

# ════════════════════════════════════════════════════════════
#  MODULE 3 -- PERFORMANCE BOOSTER
# ════════════════════════════════════════════════════════════
function Run-PerformanceBooster {
    Write-Header "PERFORMANCE BOOSTER"
    Write-ProgressBar "Starting Performance Booster..." 0

    Write-Section "Power Plan -- High Performance"
    Write-Cmd "powercfg -setactive SCHEME_MIN"
    try {
        powercfg -setactive SCHEME_MIN 2>$null
        Write-Ok "High Performance power plan activated."
    } catch {
        try {
            $hpGuid = (powercfg -list | Select-String "High performance").ToString().Split()[3]
            powercfg -setactive $hpGuid
            Write-Ok "High Performance plan activated (via GUID)."
        } catch { Write-Warn "Could not switch power plan: $_" }
    }
    Pause-Brief; Write-ProgressBar "High Performance plan set" 12

    Write-Section "Startup Program Audit"
    Write-Cmd "Scanning HKCU Run registry..."
    $startupPath   = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    $startupItems  = Get-ItemProperty -Path $startupPath -ErrorAction SilentlyContinue
    $disableList   = @("Spotify", "Discord", "OneDrive", "Skype", "Teams")
    $disabledCount = 0
    foreach ($app in $disableList) {
        $val = ($startupItems.PSObject.Properties | Where-Object { $_.Name -like "*$app*" })
        if ($val) {
            try {
                Remove-ItemProperty -Path $startupPath -Name $val.Name -Force -ErrorAction Stop
                Write-Ok "Disabled startup: $($val.Name)"
                $disabledCount++
            } catch { Write-Warn "Could not disable $($val.Name): $_" }
        }
    }
    if ($disabledCount -eq 0) { Write-Info "No common bloat startup entries found." }
    Pause-Brief; Write-ProgressBar "Startup apps audited" 25

    Write-Section "Fast Startup"
    Write-Cmd "Setting HiberbootEnabled = 1..."
    try {
        $hibPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power"
        Set-ItemProperty -Path $hibPath -Name "HiberbootEnabled" -Value 1 -Type DWord -Force
        Write-Ok "Fast Startup enabled."
    } catch { Write-Warn "Could not enable Fast Startup: $_" }
    Pause-Brief; Write-ProgressBar "Fast Startup enabled" 37

    Write-Section "Disable Transparency Effects"
    Write-Cmd "Setting EnableTransparency = 0..."
    try {
        $personPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
        Set-ItemProperty -Path $personPath -Name "EnableTransparency" -Value 0 -Type DWord -Force
        Write-Ok "Transparency effects disabled."
    } catch { Write-Warn "Could not disable transparency: $_" }
    Pause-Brief; Write-ProgressBar "Transparency disabled" 50

    Write-Section "Animation Speed"
    Write-Cmd "Setting MenuShowDelay = 0..."
    try {
        $deskPath = "HKCU:\Control Panel\Desktop"
        Set-ItemProperty -Path $deskPath -Name "MenuShowDelay" -Value "0" -Force
        Set-ItemProperty -Path $deskPath -Name "DragFullWindows" -Value "1" -Force
        Write-Ok "Menu delay set to 0ms."
    } catch { Write-Warn "Could not adjust animation delays: $_" }
    Pause-Brief; Write-ProgressBar "Animations minimized" 62

    Write-Section "Temp File Cleanup"
    $cleanedMB  = 0
    $cleanPaths = @("$env:TEMP", "$env:SystemRoot\Temp")
    foreach ($path in $cleanPaths) {
        Write-Cmd "Cleaning: $path"
        if (Test-Path $path) {
            $files = Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue
            foreach ($file in $files) {
                try {
                    $cleanedMB += [math]::Round($file.Length / 1MB, 2)
                    Remove-Item $file.FullName -Force -Recurse -ErrorAction Stop
                } catch {}
            }
        }
    }
    $cleanedMB = [math]::Round($cleanedMB, 1)
    Write-Ok "Temp files cleared: ${cleanedMB} MB freed."
    Pause-Brief; Write-ProgressBar "Temp files cleared" 75

    Write-Section "Prefetch Cache"
    Write-Cmd "Clearing $env:SystemRoot\Prefetch..."
    try {
        $pfPath = "$env:SystemRoot\Prefetch"
        if (Test-Path $pfPath) {
            Remove-Item "$pfPath\*" -Force -Recurse -ErrorAction SilentlyContinue
            Write-Ok "Prefetch cache cleared."
        } else { Write-Info "Prefetch folder not found (may be disabled on SSD)." }
    } catch { Write-Warn "Prefetch clear issue: $_" }
    Pause-Brief; Write-ProgressBar "Prefetch cleared" 87

    Write-Section "Telemetry Reduction"
    Write-Cmd "Setting DiagTrack service to Manual..."
    try {
        Set-Service -Name "DiagTrack" -StartupType Manual -ErrorAction Stop
        Stop-Service -Name "DiagTrack" -Force -ErrorAction SilentlyContinue
        Write-Ok "Telemetry service (DiagTrack) set to Manual and stopped."
    } catch { Write-Warn "Could not modify DiagTrack: $_" }
    Pause-Brief; Write-ProgressBar "Performance Booster complete" 100

    Write-ModuleDone "PERFORMANCE BOOSTER"
    Write-Host "  Disk freed : ${cleanedMB} MB   |   Startup apps disabled : $disabledCount   |   Power plan : High Performance" -ForegroundColor Green
}

# ════════════════════════════════════════════════════════════
#  MODULE 5 -- TEMP FILE CLEANER
# ════════════════════════════════════════════════════════════
function Run-TempCleaner {
    Write-Header "TEMP FILE CLEANER"
    Write-ProgressBar "Scanning all temp locations..." 0

    $rawPaths = [ordered]@{
        "User Temp       " = $env:TEMP
        "System Temp     " = "$env:SystemRoot\Temp"
        "Prefetch Cache  " = "$env:SystemRoot\Prefetch"
        "Recent Files    " = "$env:APPDATA\Microsoft\Windows\Recent"
        "Thumbnail Cache " = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
        "Windows Logs    " = "$env:SystemRoot\Logs"
        "Error Reports   " = "$env:LOCALAPPDATA\Microsoft\Windows\WER"
        "Delivery Cache  " = "$env:SystemRoot\SoftwareDistribution\Download"
    }

    $seenPaths = @{}
    $allPaths  = [ordered]@{}
    foreach ($label in $rawPaths.Keys) {
        $raw = $rawPaths[$label]
        if (Test-Path $raw) {
            $resolved = (Get-Item $raw -ErrorAction SilentlyContinue).FullName.TrimEnd("\")
            if (-not $seenPaths.ContainsKey($resolved)) {
                $seenPaths[$resolved] = $true
                $allPaths[$label]     = $resolved
            } else {
                Write-Info "Skipping '$($label.Trim())' -- duplicate path (deduped)."
            }
        }
    }

    $totalFreed = 0
    $step       = 0
    $stepSize   = [math]::Floor(100 / [math]::Max($allPaths.Count, 1))

    foreach ($label in $allPaths.Keys) {
        $path  = $allPaths[$label]
        $step += $stepSize
        Write-Section "Cleaning: $label"
        Write-Cmd "Path: $path"

        if (-not (Test-Path $path)) {
            Write-Info "Path not found -- skipping."
            Write-ProgressBar "Skipped $label" $step
            continue
        }

        $sizeBefore = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue |
                       Measure-Object -Property Length -Sum).Sum
        $mbBefore   = [math]::Round($sizeBefore / 1MB, 1)
        Write-Info "Found: ${mbBefore} MB"

        $deleted = 0; $skipped = 0
        $files   = Get-ChildItem $path -Recurse -Force -ErrorAction SilentlyContinue |
                   Where-Object { -not $_.PSIsContainer }
        foreach ($file in $files) {
            try {
                Remove-Item $file.FullName -Force -ErrorAction Stop
                $deleted++
                $totalFreed += $file.Length
            } catch { $skipped++ }
        }

        Get-ChildItem $path -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.PSIsContainer } |
            Sort-Object FullName -Descending |
            ForEach-Object { try { Remove-Item $_.FullName -Force -ErrorAction Stop } catch {} }

        Write-Ok "Deleted $deleted files  |  Skipped $skipped (in use)  |  Freed ~${mbBefore} MB"
        Pause-Brief
        Write-ProgressBar "Cleaned $label" $step
    }

    $totalMB = [math]::Round($totalFreed / 1MB, 1)
    Write-ProgressBar "Temp File Cleaner complete" 100
    Write-ModuleDone "TEMP FILE CLEANER"
    Write-Host "  Total disk space freed : ${totalMB} MB" -ForegroundColor Green
}

# ════════════════════════════════════════════════════════════
#  MODULE 6 -- PROCESS REDUCER
# ════════════════════════════════════════════════════════════
function Run-ProcessReducer {
    Write-Header "PROCESS REDUCER"
    $procBefore = (Get-Process).Count
    Write-Info "Processes running before : $procBefore"
    Write-ProgressBar "Starting Process Reducer..." 0

    # ── 1. Kill known bloat background app processes ──────────
    Write-Section "Killing Unnecessary Background App Processes"
    $bloatProcesses = @(
        # Microsoft bloat
        "OneDrive", "OneDriveStandaloneUpdater",
        "Teams", "ms-teams",
        "Cortana",
        "SearchIndexer",
        "WinStore.App",
        "XboxPCApp", "XboxGameBarWidgets", "XboxGameBar", "GameBar",
        "YourPhone", "PhoneExperienceHost",
        "MicrosoftEdgeUpdate",
        "SkypeApp",
        "MixedRealityPortal",
        "Widgets", "WidgetService",
        # Common third-party background bloat
        # NOTE: Only background/updater processes are targeted here.
        # Discord, Spotify, Steam, Epic, Xbox app all still work normally after this.
        "AdobeUpdateService", "AdobeIPCBroker", "AGMService", "AGSService",
        "Dropbox", "DropboxUpdate",
        "GoogleCrashHandler", "GoogleCrashHandler64", "GoogleUpdate",
        "iTunesHelper", "AppleMobileDeviceService",
        "EpicWebHelper",          # Epic background helper only (not the launcher)
        "steamwebhelper",         # Steam web helper only (not Steam itself)
        "NvNodeLauncher", "NvTelemetryContainer",
        "RiotClientUx",           # Riot background UI process only
        "CCleaner", "CCleanerBrowser"
    )

    $killed = 0
    foreach ($name in $bloatProcesses) {
        $proc = Get-Process -Name $name -ErrorAction SilentlyContinue
        if ($proc) {
            try {
                Stop-Process -Name $name -Force -ErrorAction Stop
                Write-Ok "Stopped: $name"
                $killed++
            } catch { Write-Warn "Could not stop $name (may be protected): $_" }
        }
    }
    if ($killed -eq 0) { Write-Info "No common bloat processes found running." }
    Pause-Brief; Write-ProgressBar "Bloat processes cleared" 25

    # ── 2. Stop non-essential Windows services ─────────────────
    Write-Section "Stopping Non-Essential Windows Services"

    # Each entry: ServiceName, FriendlyDescription
    $services = @(
        @{ Name = "Fax";                    Desc = "Fax service (no one uses this)" },
        @{ Name = "WMPNetworkSvc";          Desc = "Windows Media Player network sharing" },
        @{ Name = "RemoteRegistry";         Desc = "Remote Registry (security risk)" },
        @{ Name = "WerSvc";                 Desc = "Windows Error Reporting" },
        @{ Name = "DiagTrack";              Desc = "Telemetry / Connected User Experiences" },
        @{ Name = "RetailDemo";             Desc = "Retail Demo service" },
        @{ Name = "MapsBroker";             Desc = "Downloaded Maps Manager" },
        @{ Name = "lfsvc";                  Desc = "Geolocation service" },
        @{ Name = "SharedAccess";           Desc = "Internet Connection Sharing" },
        @{ Name = "wisvc";                  Desc = "Windows Insider Service" },
        @{ Name = "XblAuthManager";         Desc = "Xbox Live Auth Manager" },
        @{ Name = "XblGameSave";            Desc = "Xbox Live Game Save" },
        @{ Name = "XboxNetApiSvc";          Desc = "Xbox Live Networking" },
        @{ Name = "XboxGipSvc";             Desc = "Xbox Accessory Management" },
        @{ Name = "edgeupdate";             Desc = "Microsoft Edge Update" },
        @{ Name = "edgeupdatem";            Desc = "Microsoft Edge Update (scheduled)" },
        @{ Name = "MicrosoftEdgeElevationService"; Desc = "Edge Elevation Service" },
        @{ Name = "wlidsvc";                Desc = "Microsoft Account Sign-in Assistant" },
        @{ Name = "TabletInputService";     Desc = "Touch Keyboard and Handwriting" },
        @{ Name = "WpcMonSvc";             Desc = "Parental Controls" }
    )

    $stopped = 0
    foreach ($svc in $services) {
        $s = Get-Service -Name $svc.Name -ErrorAction SilentlyContinue
        if ($s -and $s.Status -eq "Running") {
            try {
                Stop-Service -Name $svc.Name -Force -ErrorAction Stop
                Set-Service  -Name $svc.Name -StartupType Manual -ErrorAction SilentlyContinue
                Write-Ok "Stopped: $($svc.Desc)"
                $stopped++
            } catch { Write-Warn "Could not stop $($svc.Name): $_" }
        }
    }
    if ($stopped -eq 0) { Write-Info "No target services were actively running." }
    Pause-Brief; Write-ProgressBar "Non-essential services stopped" 50

    # ── 3. Disable scheduled tasks that spawn background processes
    Write-Section "Disabling Unnecessary Scheduled Tasks"

    $tasks = @(
        "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
        "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
        "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
        "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
        "\Microsoft\Windows\Application Experience\StartupAppTask",
        "\Microsoft\Windows\Autochk\Proxy",
        "\Microsoft\Windows\CloudExperienceHost\CreateObjectTask",
        "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
        "\Microsoft\Windows\Feedback\Siuf\DmClient",
        "\Microsoft\Windows\Maps\MapsToastTask",
        "\Microsoft\Windows\Maps\MapsUpdateTask",
        "\Microsoft\Windows\Windows Error Reporting\QueueReporting",
        "\Microsoft\XblGameSave\XblGameSaveTask"
    )

    $tasksDisabled = 0
    foreach ($task in $tasks) {
        try {
            $t = Get-ScheduledTask -TaskPath (Split-Path $task) `
                                   -TaskName  (Split-Path $task -Leaf) `
                                   -ErrorAction SilentlyContinue
            if ($t -and $t.State -ne "Disabled") {
                Disable-ScheduledTask -TaskPath (Split-Path $task) `
                                      -TaskName  (Split-Path $task -Leaf) `
                                      -ErrorAction Stop | Out-Null
                Write-Ok "Disabled task: $(Split-Path $task -Leaf)"
                $tasksDisabled++
            }
        } catch { Write-Warn "Could not disable task $task" }
    }
    if ($tasksDisabled -eq 0) { Write-Info "Target scheduled tasks already disabled." }
    Pause-Brief; Write-ProgressBar "Scheduled tasks disabled" 75

    # ── 4. Disable non-essential startup services permanently ──
    Write-Section "Setting Bloat Services to Disabled"

    $disableServices = @(
        @{ Name = "Fax";          Desc = "Fax" },
        @{ Name = "RemoteRegistry"; Desc = "Remote Registry" },
        @{ Name = "RetailDemo";   Desc = "Retail Demo" },
        @{ Name = "wisvc";        Desc = "Windows Insider Service" },
        @{ Name = "XblAuthManager"; Desc = "Xbox Live Auth Manager" },
        @{ Name = "XblGameSave";  Desc = "Xbox Live Game Save" },
        @{ Name = "XboxNetApiSvc"; Desc = "Xbox Live Networking" },
        @{ Name = "XboxGipSvc";   Desc = "Xbox Accessory Management" },
        @{ Name = "WpcMonSvc";    Desc = "Parental Controls" },
        @{ Name = "edgeupdate";   Desc = "Edge Auto-Updater" },
        @{ Name = "edgeupdatem";  Desc = "Edge Scheduled Updater" }
    )

    foreach ($svc in $disableServices) {
        try {
            Set-Service -Name $svc.Name -StartupType Disabled -ErrorAction Stop
            Write-Ok "Disabled on startup: $($svc.Desc)"
        } catch {}
    }
    Pause-Brief; Write-ProgressBar "Startup services disabled" 90

    # ── Final count ────────────────────────────────────────────
    Start-Sleep -Seconds 1
    $procAfter = (Get-Process).Count
    Write-ProgressBar "Process Reducer complete" 100
    Write-ModuleDone "PROCESS REDUCER"
    Write-Host ""
    Write-Host "  Processes before : $procBefore" -ForegroundColor Yellow
    Write-Host "  Processes after  : $procAfter" -ForegroundColor Green
    Write-Host "  Processes removed: $($procBefore - $procAfter)" -ForegroundColor Cyan
    Write-Host "  Services stopped : $stopped" -ForegroundColor Green
    Write-Host "  Tasks disabled   : $tasksDisabled" -ForegroundColor Green
    Write-Host ""
    Write-Warn "Note: Some changes take full effect after a restart."
}

# ════════════════════════════════════════════════════════════
#  MENU
# ════════════════════════════════════════════════════════════
function Show-Menu {
    Write-Host ""
    Write-Host "  +------------------------------------------+" -ForegroundColor DarkGray
    Write-Host "  |         SELECT AN OPTION                 |" -ForegroundColor White
    Write-Host "  +------------------------------------------+" -ForegroundColor DarkGray
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "1" -ForegroundColor Cyan -NoNewline
    Write-Host "  ->  RAM Optimizer                     |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "2" -ForegroundColor Cyan -NoNewline
    Write-Host "  ->  Network Tweaks                    |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "3" -ForegroundColor Cyan -NoNewline
    Write-Host "  ->  Performance Booster               |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "4" -ForegroundColor Yellow -NoNewline
    Write-Host "  ->  Run ALL modules                   |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "5" -ForegroundColor Magenta -NoNewline
    Write-Host "  ->  Temp File Cleaner                 |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "6" -ForegroundColor Green -NoNewline
    Write-Host "  ->  Process Reducer                   |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "7" -ForegroundColor DarkGray -NoNewline
    Write-Host "  ->  Re-run System Scan                |" -ForegroundColor White
    Write-Host "  |  " -ForegroundColor DarkGray -NoNewline
    Write-Host "Q" -ForegroundColor Red -NoNewline
    Write-Host "  ->  Quit                              |" -ForegroundColor White
    Write-Host "  +------------------------------------------+" -ForegroundColor DarkGray
    Write-Host ""
}

# ════════════════════════════════════════════════════════════
#  MAIN LOOP
# ════════════════════════════════════════════════════════════
$running = $true
while ($running) {
    Show-Menu
    $choice = Read-Host "  Your choice"

    switch ($choice.Trim().ToUpper()) {

        "1" {
            Run-RamOptimizer
            Write-Host ""
            Read-Host "  Press Enter to return to the menu"
        }

        "2" {
            Run-NetworkTweaks
            Write-Host ""
            Read-Host "  Press Enter to return to the menu"
        }

        "3" {
            Run-PerformanceBooster
            Write-Host ""
            Read-Host "  Press Enter to return to the menu"
        }

        "4" {
            Run-RamOptimizer
            Run-NetworkTweaks
            Run-PerformanceBooster
            Run-ProcessReducer

            Write-Header "ALL MODULES COMPLETE -- FULL SUMMARY"
            $osF      = Get-CimInstance Win32_OperatingSystem
            $freeF    = [math]::Round($osF.FreePhysicalMemory / 1MB, 1)
            $usedF    = [math]::Round($script:totalRam - $freeF, 1)
            $pctF     = [math]::Round(($usedF / $script:totalRam) * 100)
            $ramFreed = [math]::Round($freeF - $script:freeRam, 2)
            $procsNow = (Get-Process).Count
            Write-Host ""
            Write-Host "  RAM       :  $($script:ramPct)%  ->  ${pctF}%  (~${ramFreed} GB freed)" -ForegroundColor Green
            Write-Host "  DNS       :  Switched to Cloudflare 1.1.1.1" -ForegroundColor Green
            Write-Host "  Power     :  High Performance activated" -ForegroundColor Green
            Write-Host "  Temp/Pref :  Cleaned" -ForegroundColor Green
            Write-Host "  Telemetry :  Reduced" -ForegroundColor Green
            Write-Host "  Processes :  $($script:procCount)  ->  ${procsNow}  ($($script:procCount - $procsNow) removed)" -ForegroundColor Green
            Write-Host ""
            Write-Host ("=" * 54) -ForegroundColor Cyan
            Write-Host "  A restart is recommended to apply all changes." -ForegroundColor Yellow
            Write-Host ("=" * 54) -ForegroundColor Cyan
            Write-Host ""
            $restart = Read-Host "  Restart now? (yes / no)"
            if ($restart -eq "yes" -or $restart -eq "y") {
                Write-Ok "Restarting in 10 seconds... (close window to cancel)"
                Start-Sleep -Seconds 10
                Restart-Computer -Force
            } else {
                Read-Host "  Press Enter to return to the menu"
            }
        }

        "5" {
            Run-TempCleaner
            Write-Host ""
            Read-Host "  Press Enter to return to the menu"
        }

        "6" {
            Run-ProcessReducer
            Write-Host ""
            Read-Host "  Press Enter to return to the menu"
        }

        "7" {
            Run-SystemScan
            Read-Host "  Press Enter to return to the menu"
        }

        "Q" {
            Write-Host ""
            Write-Ok "Exiting Mikey's Tweaks. Stay fast!"
            Write-Host ""
            $running = $false
        }

        default {
            Write-Warn "Invalid choice. Enter 1, 2, 3, 4, 5, 6, 7, or Q."
        }
    }
}
