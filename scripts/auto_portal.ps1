param(
    [switch]$DryRun
)

$ErrorActionPreference = 'SilentlyContinue'

$scriptsDir = $PSScriptRoot
$rootDir = Split-Path -Parent $scriptsDir
$configPath = Join-Path $rootDir 'config.json'
$logPath = Join-Path $rootDir 'auto_portal.log'

# Load config with safe defaults
$config = [PSCustomObject]@{
    taskName       = 'CampusWifiAutoPortal'
    ssidPrefixes   = @('ChinaNet-')
    portalUrl      = 'http://www.qq.com/'
    browserPath    = ''
    delaySeconds   = 2
    probeTimeoutMs = 3000
    enableLog      = $true
}

if (Test-Path $configPath) {
    try {
        $loaded = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($loaded.ssidPrefixes) { $config.ssidPrefixes = @($loaded.ssidPrefixes) }
        if ($loaded.portalUrl) { $config.portalUrl = [string]$loaded.portalUrl }
        if ($null -ne $loaded.browserPath) { $config.browserPath = [string]$loaded.browserPath }
        if ($null -ne $loaded.delaySeconds) { $config.delaySeconds = [int]$loaded.delaySeconds }
        if ($null -ne $loaded.probeTimeoutMs) { $config.probeTimeoutMs = [int]$loaded.probeTimeoutMs }
        if ($null -ne $loaded.enableLog) { $config.enableLog = [bool]$loaded.enableLog }
    } catch {
        # Fallback to defaults if config.json is malformed
    }
}

function Write-Log([string]$msg) {
    if ($DryRun) {
        Write-Host "[TEST] $msg"
        return
    }
    if (-not $config.enableLog) { return }
    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    "$ts $msg" | Out-File -FilePath $logPath -Encoding UTF8 -Append
}

# 1. Read current connected Wi-Fi SSID
$wlanInfo = netsh wlan show interfaces
$ssidLine = $wlanInfo | Select-String -Pattern '^\s*SSID\s*:\s*(.+)$' | Select-Object -First 1
if (-not $ssidLine) {
    Write-Log '当前未连接到任何 Wi-Fi，已跳过。'
    exit 0
}
$ssid = $ssidLine.Matches[0].Groups[1].Value.Trim()

# 2. Match SSID prefixes (case-insensitive)
$matched = $false
foreach ($prefix in $config.ssidPrefixes) {
    if ([string]::IsNullOrWhiteSpace($prefix)) { continue }
    if ($ssid.StartsWith($prefix.Trim(), [System.StringComparison]::OrdinalIgnoreCase)) {
        $matched = $true
        break
    }
}

if (-not $matched) {
    Write-Log "当前 Wi-Fi [$ssid] 不在目标前缀列表 [$($config.ssidPrefixes -join ', ')] 中，已跳过。"
    exit 0
}

Write-Log "已连接到目标 Wi-Fi [$ssid]，准备检测是否需要认证..."

# 3. Check duplicate portable browser window if a custom browserPath is configured
$useCustomBrowser = (-not [string]::IsNullOrWhiteSpace($config.browserPath))
if ($useCustomBrowser -and (Test-Path $config.browserPath)) {
    $exeName = [System.IO.Path]::GetFileName($config.browserPath)
    $procs = Get-CimInstance Win32_Process -Filter "Name='$exeName'"
    if ($procs) {
        foreach ($p in $procs) {
            if ($p.ExecutablePath -and ($p.ExecutablePath -ieq $config.browserPath)) {
                Write-Log "指定浏览器 [$($config.browserPath)] 已在运行，跳过重复弹窗。"
                exit 0
            }
        }
    }
}

# 4. Wait briefly for DHCP/gateway to settle
if (-not $DryRun -and $config.delaySeconds -gt 0) {
    Start-Sleep -Seconds $config.delaySeconds
}

# 5. Probe internet connectivity (captive portal check)
$hasInternet = $false
try {
    $req = [System.Net.HttpWebRequest]::Create('http://www.msftconnecttest.com/connecttest.txt')
    $req.Method = 'GET'
    $req.AllowAutoRedirect = $false
    $req.Timeout = $config.probeTimeoutMs
    $req.ReadWriteTimeout = $config.probeTimeoutMs
    $req.Proxy = $null
    $resp = $req.GetResponse()
    if ($resp.StatusCode -eq [System.Net.HttpStatusCode]::OK) {
        $reader = New-Object System.IO.StreamReader($resp.GetResponseStream())
        $body = $reader.ReadToEnd().Trim()
        $reader.Close()
        if ($body -eq 'Microsoft Connect Test') {
            $hasInternet = $true
        }
    }
    $resp.Close()
} catch {
    $hasInternet = $false
}

if ($hasInternet) {
    Write-Log "Wi-Fi [$ssid] 当前已可正常访问外网（已认证），无需弹窗。"
    exit 0
}

# 6. Open portal URL in configured browser or system default browser
if ($DryRun) {
    if ($useCustomBrowser) {
        Write-Log "需要认证！实际运行将启动浏览器 [$($config.browserPath)] 打开 [$($config.portalUrl)]。"
    } else {
        Write-Log "需要认证！实际运行将用系统默认浏览器打开 [$($config.portalUrl)]。"
    }
    exit 0
}

if ($useCustomBrowser) {
    if (Test-Path $config.browserPath) {
        $workDir = Split-Path -Parent $config.browserPath
        Write-Log "需要认证，正在启动指定浏览器 [$($config.browserPath)] 打开 [$($config.portalUrl)]。"
        Start-Process -FilePath $config.browserPath -ArgumentList $config.portalUrl -WorkingDirectory $workDir
    } else {
        Write-Log "警告：配置的浏览器路径不存在 [$($config.browserPath)]，改用系统默认浏览器打开 [$($config.portalUrl)]。"
        Start-Process -FilePath $config.portalUrl
    }
} else {
    Write-Log "需要认证，正在使用系统默认浏览器打开 [$($config.portalUrl)]。"
    Start-Process -FilePath $config.portalUrl
}
