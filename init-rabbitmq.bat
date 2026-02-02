@echo off
chcp 65001 >nul
echo ========================================
echo    RabbitMQ初始化脚本
echo ========================================
echo.

echo [检查] 检查RabbitMQ容器是否运行...
docker ps | findstr "mall-rabbitmq" >nul
if %errorlevel% neq 0 (
    echo [错误] RabbitMQ容器未运行，请先启动: docker-compose up -d rabbitmq
    pause
    exit /b 1
)

echo [执行] 正在配置RabbitMQ...
echo.

echo [1/4] 创建虚拟主机 /mall...
docker exec mall-rabbitmq rabbitmqctl add_vhost /mall

echo [2/4] 创建用户 mall...
docker exec mall-rabbitmq rabbitmqctl add_user mall mall 2>nul || echo [提示] 用户已存在，跳过创建

echo [3/4] 设置用户权限...
docker exec mall-rabbitmq rabbitmqctl set_permissions -p /mall mall ".*" ".*" ".*"

echo [4/4] 设置用户标签...
docker exec mall-rabbitmq rabbitmqctl set_user_tags mall administrator

echo.
echo ========================================
echo    RabbitMQ配置完成！
echo ========================================
echo.
echo 管理界面: http://localhost:15672
echo 用户名: mall
echo 密码: mall
echo 虚拟主机: /mall
echo.
pause
