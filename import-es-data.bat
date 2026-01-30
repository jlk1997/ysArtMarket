@echo off
chcp 65001 >nul
echo ========================================
echo   导入商品数据到Elasticsearch
echo ========================================
echo.

echo 正在导入商品数据...
echo.

REM 使用PowerShell发送POST请求
powershell -Command "$response = Invoke-WebRequest -Uri 'http://localhost:8081/esProduct/importAll' -Method POST -UseBasicParsing; Write-Host $response.Content"

echo.
echo.
echo ========================================
echo 导入完成！
echo.
echo 现在可以测试搜索功能了：
echo   访问: http://localhost:8081/esProduct/search?keyword=apple
echo   或使用Swagger UI: http://localhost:8081/swagger-ui/index.html
echo ========================================
echo.
pause
