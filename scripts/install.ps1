$ErrorActionPreference = 'Stop'

$scriptsDir = $PSScriptRoot
$rootDir = Split-Path -Parent $scriptsDir
$configPath = Join-Path $rootDir 'config.json'
$vbsPath = Join-Path $scriptsDir 'launch_hidden.vbs'

Write-Host '========================================================' -ForegroundColor Cyan
Write-Host '   Campus Wi-Fi Auto Portal 一键安装向导 (Windows)' -ForegroundColor Cyan
Write-Host '========================================================' -ForegroundColor Cyan
Write-Host ''
Write-Host '功能说明：'
Write-Host '  1. 连上指定校园网 Wi-Fi 且未认证时，自动静默弹出认证页。'
Write-Host '  2. 已认证或连接其他 Wi-Fi 时不弹窗、无黑框打扰。'
Write-Host '  3. 可选关闭电池模式下的无线网卡节能，减少息屏/待机掉线。'
Write-Host ''

# Load existing config as default values
$defaultTaskName = 'CampusWifiAutoPortal'
$defaultPrefixes = 'ChinaNet-'
$defaultPortalUrl = 'http://www.qq.com/'
$defaultBrowserPath = ''
$defaultDelay = 2
$defaultTimeout = 3000

if (Test-Path $configPath) {
    try {
        $old = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($old.taskName) { $defaultTaskName = [string]$old.taskName }
        if ($old.ssidPrefixes) { $defaultPrefixes = (@($old.ssidPrefixes) -join ',') }
        if ($old.portalUrl) { $defaultPortalUrl = [string]$old.portalUrl }
        if ($null -ne $old.browserPath) { $defaultBrowserPath = [string]$old.browserPath }
        if ($null -ne $old.delaySeconds) { $defaultDelay = [int]$old.delaySeconds }
        if ($null -ne $old.probeTimeoutMs) { $defaultTimeout = [int]$old.probeTimeoutMs }
    } catch {}
}

# Step 1: Wi-Fi SSID prefixes
$inputPrefixes = Read-Host "1) 请输入要监听的 Wi-Fi 名称前缀（多个用英文逗号隔开，直接回车默认 [$defaultPrefixes]）"
if ([string]::IsNullOrWhiteSpace($inputPrefixes)) {
    $prefixArray = @($defaultPrefixes -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
} else {
    $prefixArray = @($inputPrefixes -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
}

# Step 2: Portal trigger URL
$inputUrl = Read-Host "2) 请输入用于触发跳转的纯 HTTP 地址（直接回车默认 [$defaultPortalUrl]）"
if ([string]::IsNullOrWhiteSpace($inputUrl)) {
    $portalUrl = $defaultPortalUrl
} else {
    $portalUrl = $inputUrl.Trim()
}

# Step 3: Optional custom browser path
$browserHint = if ([string]::IsNullOrWhiteSpace($defaultBrowserPath)) { '系统默认浏览器' } else { $defaultBrowserPath }
Write-Host "3) 请输入用于弹出认证页的浏览器 .exe 完整路径（可把文件拖进窗口，直接回车保持 [$browserHint]，输入 clear 恢复系统默认浏览器）："
$inputBrowser = Read-Host '   浏览器路径'
if ([string]::IsNullOrWhiteSpace($inputBrowser)) {
    $browserPath = $defaultBrowserPath
} elseif ($inputBrowser.Trim().ToLower() -eq 'clear') {
    $browserPath = ''
} else {
    $browserPath = $inputBrowser.Trim().Trim('"')
    if (-not (Test-Path $browserPath)) {
        Write-Host "   [提示] 当前未找到文件 [$browserPath]，仍会写入配置；若不存在运行时将回退到系统默认浏览器。" -ForegroundColor Yellow
    }
}

# Step 4: Save config.json
$newConfig = [ordered]@{
    taskName       = $defaultTaskName
    ssidPrefixes   = $prefixArray
    portalUrl      = $portalUrl
    browserPath    = $browserPath
    delaySeconds   = $defaultDelay
    probeTimeoutMs = $defaultTimeout
    enableLog      = $true
}
$jsonText = $newConfig | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($configPath, $jsonText + "`r`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Host ''
Write-Host "[OK] 已保存配置到: $configPath" -ForegroundColor Green

# Step 5: Register Windows Scheduled Task triggered by WLAN AutoConfig EventID 8001
$sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$escapedVbs = [System.Security.SecurityElement]::Escape($vbsPath)
$tempXml = Join-Path $env:TEMP "$defaultTaskName.xml"

$xmlContent = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>Auto-open campus network portal page when connected to target Wi-Fi</Description>
  </RegistrationInfo>
  <Triggers>
    <EventTrigger>
      <Enabled>true</Enabled>
      <Subscription>&lt;QueryList&gt;&lt;Query Id="0" Path="Microsoft-Windows-WLAN-AutoConfig/Operational"&gt;&lt;Select Path="Microsoft-Windows-WLAN-AutoConfig/Operational"&gt;*[System[Provider[@Name='Microsoft-Windows-WLAN-AutoConfig'] and EventID=8001]]&lt;/Select&gt;&lt;/Query&gt;&lt;/QueryList&gt;</Subscription>
    </EventTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$sid</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>false</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT5M</ExecutionTimeLimit>
    <Priority>7</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>wscript.exe</Command>
      <Arguments>"$escapedVbs"</Arguments>
    </Exec>
  </Actions>
</Task>
"@

[System.IO.File]::WriteAllText($tempXml, $xmlContent, [System.Text.Encoding]::Unicode)
try {
    $res = & schtasks.exe /Create /TN $defaultTaskName /XML $tempXml /F 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "schtasks 注册失败: $res"
    }
    Write-Host "[OK] 已注册 Windows 计划任务: $defaultTaskName" -ForegroundColor Green
} finally {
    if (Test-Path $tempXml) { Remove-Item -Path $tempXml -Force -ErrorAction SilentlyContinue }
}

# Step 6: Optional Wi-Fi power saving optimization
Write-Host ''
$optPower = Read-Host '4) 是否将当前电源方案的无线网卡节能设为「最高性能」以减少待机掉线？(Y/n，默认 Y)'
if ([string]::IsNullOrWhiteSpace($optPower) -or $optPower.Trim().ToLower() -eq 'y') {
    try {
        & powercfg.exe /setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 | Out-Null
        & powercfg.exe /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 | Out-Null
        & powercfg.exe /setactive SCHEME_CURRENT | Out-Null
        Write-Host '[OK] 已将插电与电池模式下的无线网卡节能均设为「最高性能」。' -ForegroundColor Green
    } catch {
        Write-Host '[提示] 无线网卡节能设置未能自动修改，可手动在控制面板电源选项中调整。' -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host '========================================================' -ForegroundColor Green
Write-Host '安装完成！请勿移动或删除本文件夹，否则任务将找不到脚本。' -ForegroundColor Green
Write-Host '如需卸载，双击「一键卸载.bat」即可。' -ForegroundColor Green
Write-Host '========================================================' -ForegroundColor Green
