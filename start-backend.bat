@echo off
chcp 65001 >nul
echo ========================================
echo    Mall电商系统 - 后端服务启动脚本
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
echo    开始启动后端服务
echo ========================================
echo.

echo [1/3] 启动 mall-admin (端口: 8080)...
start "mall-admin" cmd /k "cd /d %~dp0mall\mall-admin && echo [mall-admin] 正在启动... && mvn spring-boot:run"
echo [等待] 等待mall-admin启动...
timeout /t 15 /nobreak

echo.
echo [2/3] 启动 mall-portal (端口: 8085)...
start "mall-portal" cmd /k "cd /d %~dp0mall\mall-portal && echo [mall-portal] 正在启动... && mvn spring-boot:run"
echo [等待] 等待mall-portal启动...
timeout /t 15 /nobreak

echo.
echo [3/3] 启动 mall-search (端口: 8081)...
start "mall-search" cmd /k "cd /d %~dp0mall\mall-search && echo [mall-search] 正在启动... && mvn spring-boot:run"

echo.
echo ========================================
echo    服务启动完成！
echo ========================================
echo.
echo 服务访问地址：
echo   - mall-admin:   http://localhost:8080/swagger-ui/index.html
echo   - mall-portal:  http://localhost:8085/swagger-ui/index.html
echo   - mall-search:  http://localhost:8081/swagger-ui/index.html
echo.
echo 注意：
echo   1. 首次启动可能需要较长时间下载依赖
echo   2. mall-search启动后需要导入数据: POST http://localhost:8081/esProduct/importAll
echo   3. 查看日志请查看对应的命令行窗口
echo.
pause
