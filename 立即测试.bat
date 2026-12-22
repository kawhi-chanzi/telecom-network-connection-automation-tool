@echo off
chcp 65001 >nul
echo 正在以演练模式测试当前网络匹配与认证探测逻辑（不会真实弹出浏览器）...
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\auto_portal.ps1" -DryRun
echo.
pause
