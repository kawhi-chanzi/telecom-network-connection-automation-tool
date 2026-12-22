$ErrorActionPreference = 'SilentlyContinue'

$scriptsDir = $PSScriptRoot
$rootDir = Split-Path -Parent $scriptsDir
$configPath = Join-Path $rootDir 'config.json'

$taskName = 'CampusWifiAutoPortal'
if (Test-Path $configPath) {
    try {
        $cfg = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($cfg.taskName) { $taskName = [string]$cfg.taskName }
    } catch {}
}

Write-Host "正在移除 Windows 计划任务 [$taskName]..." -ForegroundColor Cyan
$res = & schtasks.exe /Delete /TN $taskName /F 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] 已成功卸载计划任务 [$taskName]！" -ForegroundColor Green
} else {
    Write-Host "[提示] 任务 [$taskName] 不存在或已被删除。" -ForegroundColor Yellow
}

Write-Host ''
$restorePower = Read-Host '是否将电池模式下的无线网卡节能恢复为 Windows 默认「中等节能」？(y/N，默认 N)'
if ($restorePower.Trim().ToLower() -eq 'y') {
    & powercfg.exe /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 2 | Out-Null
    & powercfg.exe /setactive SCHEME_CURRENT | Out-Null
    Write-Host '[OK] 已恢复电池模式无线网卡节能为「中等节能」。' -ForegroundColor Green
}

Write-Host ''
Write-Host '卸载完成，现在可以安全删除整个文件夹。' -ForegroundColor Green
