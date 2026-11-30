param(
    [ValidateSet('Install', 'Start', 'Status')]
    [string]$Action = 'Start'
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Join-Path $env:LOCALAPPDATA 'FirefoxMCP'
$launcher = Join-Path $root 'windows.ps1'

if ($Action -eq 'Start') {
    $running = @(Get-Process firefox -ErrorAction SilentlyContinue)
    if ($running.Count) {
        $instances = Join-Path $env:USERPROFILE '.firefox-devtools-mcp\instances'
        if ($running | Where-Object { Test-Path (Join-Path $instances "$($_.Id).port") }) {
            Write-Host 'Firefox dynamic remote control is already started.'
            exit 0
        }
        throw 'Exit Firefox normally before using Firefox (Agent Control). This command does not close an existing browser.'
    }
    $firefox = @(
        "$env:ProgramFiles\Mozilla Firefox\firefox.exe"
        "${env:ProgramFiles(x86)}\Mozilla Firefox\firefox.exe"
        "$env:LOCALAPPDATA\Mozilla Firefox\firefox.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $firefox) { throw 'Firefox was not found.' }
    New-Item -ItemType Directory -Force -Path $root | Out-Null
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes
    Start-Process -FilePath $firefox -ArgumentList '-jsconsole' | Out-Null
    $desktop = [System.Windows.Automation.AutomationElement]::RootElement
    $condition = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, 'Parent process Browser Console')
    $deadline = (Get-Date).AddSeconds(20)
    do {
        Start-Sleep -Milliseconds 300
        $console = $desktop.FindFirst([System.Windows.Automation.TreeScope]::Children, $condition)
    } while (-not $console -and (Get-Date) -lt $deadline)
    if (-not $console) { throw 'Browser Console did not open. See the Firefox setup instructions in the dotfiles README.' }
    $edits = $console.FindAll([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Edit)))
    $consoleInputs = @($edits | Where-Object { $_.Current.Name -ne 'Filter Output' })
    if ($consoleInputs.Count -ne 1) { throw 'Enable devtools.chrome.enabled in about:config, then exit Firefox and retry.' }
    $resultPath = Join-Path $root ('dynamic-start-' + [guid]::NewGuid() + '.json')
    $resultLiteral = ConvertTo-Json -Compress $resultPath
    $code = 'void (async () => { try { Services.prefs.setBoolPref("remote.experimental.dynamicstart.enabled", true); Services.prefs.setIntPref("marionette.port", 2828); const s=ChromeUtils.importESModule("moz-src:///browser/components/remotecontrol/RemoteControlServers.sys.mjs").RemoteControlServers; await s.start(); const m=ChromeUtils.importESModule("chrome://remote/content/components/Marionette.sys.mjs").Marionette; const b=ChromeUtils.importESModule("chrome://remote/content/components/RemoteAgent.sys.mjs").RemoteAgent; await IOUtils.writeJSON(' + $resultLiteral + ', {ok:s.runningDynamically && m.running && b.running && m.server.port === 2828 && !m.isBrowserAutomationRunning && !b.isBrowserAutomationRunning}); } catch(e) { await IOUtils.writeJSON(' + $resultLiteral + ', {ok:false,error:String(e)}); } })()'
    $shell = New-Object -ComObject WScript.Shell
    if (-not $shell.AppActivate('Browser Console')) { throw 'Browser Console could not be focused.' }
    $consoleInputs[0].SetFocus()
    $inputValue = $consoleInputs[0].GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
    $inputValue.SetValue($code)
    try {
        [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
        $deadline = (Get-Date).AddSeconds(15)
        while (-not (Test-Path $resultPath) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 300 }
        if (-not (Test-Path $resultPath)) { throw 'Dynamic control did not start. Check Browser Console for an error.' }
        $result = Get-Content -Raw $resultPath | ConvertFrom-Json
        if (-not $result.ok) { throw "Dynamic control failed: $($result.error)" }
    } finally {
        if (Test-Path $resultPath) { Remove-Item -LiteralPath $resultPath }
    }
    $console.GetCurrentPattern([System.Windows.Automation.WindowPattern]::Pattern).Close()
    Write-Host 'Firefox dynamic remote control is ready. Approve its prompt when an agent connects.'
    exit 0
}

if ($Action -eq 'Status') {
    [pscustomobject]@{
        launcher = $launcher
        firefoxProcessIds = @(Get-Process firefox -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id)
        listeners = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
            Where-Object { $_.LocalPort -in 2828, 9222 } |
            Select-Object LocalAddress, LocalPort, OwningProcess)
    } | ConvertTo-Json -Depth 3
    exit 0
}

$firefox = @(
    "$env:ProgramFiles\Mozilla Firefox\firefox.exe"
    "${env:ProgramFiles(x86)}\Mozilla Firefox\firefox.exe"
    "$env:LOCALAPPDATA\Mozilla Firefox\firefox.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $firefox) { throw 'Install Firefox before running this setup.' }
New-Item -ItemType Directory -Force -Path $root | Out-Null
if ($PSCommandPath -ne $launcher) {
    Copy-Item -LiteralPath $PSCommandPath -Destination $launcher -Force
}

$shortcuts = Join-Path ([Environment]::GetFolderPath('Programs')) 'Firefox MCP'
New-Item -ItemType Directory -Force -Path $shortcuts | Out-Null
$shortcutPath = Join-Path $shortcuts 'Firefox (Agent Control).lnk'
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $PSHOME 'powershell.exe'
$shortcut.Arguments = "-STA -NoLogo -NoProfile -ExecutionPolicy Bypass -File `"$launcher`" -Action Start"
$shortcut.WorkingDirectory = Split-Path $firefox
$shortcut.IconLocation = "$firefox,0"
$shortcut.Description = 'Start normal Firefox with native dynamic remote control.'
$shortcut.Save()
Write-Host "Installed Windows launcher: $launcher"
Write-Host "Created Start menu shortcut: $shortcutPath"
Write-Host 'Exit Firefox normally, then open Firefox (Agent Control). Setup does not restart it.'
