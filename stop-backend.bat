@echo off
chcp 65001 >nul
echo ========================================
echo    Mall电商系统 - 停止后端服务
echo ========================================
echo.

echo [停止] 正在停止所有后端服务...

taskkill /FI "WINDOWTITLE eq mall-admin*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq mall-portal*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq mall-search*" /T /F >nul 2>&1

echo [完成] 所有后端服务已停止
echo.
pause
