@echo off
chcp 65001 >nul
echo ========================================
echo    Mall电商系统 - 管理后台启动脚本
echo ========================================
echo.

echo [检查] 检查Docker服务状态...
docker ps >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] Docker未运行，请先启动Docker Desktop！
    pause
    exit /b 1
)

echo [检查] 检查中间件服务...
docker ps --format "table {{.Names}}\t{{.Status}}" | findstr "mall-" >nul
if %errorlevel% neq 0 (
    echo [警告] 中间件服务可能未启动，请先运行: docker-compose up -d
    echo.
    set /p start_docker="是否现在启动Docker服务? (Y/N): "
    if /i "%start_docker%"=="Y" (
        echo [启动] 正在启动Docker服务...
        docker-compose up -d
        echo [等待] 等待服务启动...
        timeout /t 15 /nobreak
    )
)

echo.
echo ========================================
echo    开始启动管理后台
echo ========================================
echo.

echo [1/2] 启动后端服务 mall-admin (端口: 8080)...
start "mall-admin" cmd /k "cd /d %~dp0mall\mall-admin && echo [mall-admin] 正在启动... && mvn spring-boot:run"
echo [等待] 等待mall-admin启动...
timeout /t 15 /nobreak

echo.
echo [2/2] 启动前端服务 mall-admin-web (端口: 8090)...
cd /d %~dp0mall-admin-web

echo [检查] 检查node_modules是否存在...
if not exist "node_modules" (
    echo [安装] 首次运行，正在安装依赖包...
    call npm install
    if %errorlevel% neq 0 (
        echo [错误] 依赖安装失败，请检查网络连接和Node.js环境
        pause
        exit /b 1
    )
)

start "mall-admin-web" cmd /k "cd /d %~dp0mall-admin-web && echo [mall-admin-web] 正在启动... && npm run dev"

echo.
echo ========================================
echo    服务启动完成！
echo ========================================
echo.
echo 访问地址：
echo   - 管理后台前端:  http://localhost:8090
echo   - 后端API文档:   http://localhost:8080/swagger-ui/index.html
echo.
echo 默认登录账号：
echo   - 用户名: admin
echo   - 密码:   macro123
echo.
echo 注意：
echo   1. 首次启动可能需要较长时间下载依赖
echo   2. 后端服务启动后，前端才能正常访问
echo   3. 查看日志请查看对应的命令行窗口
echo.
pause
