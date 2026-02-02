@echo off
chcp 65001 >nul
echo ========================================
echo   检查Elasticsearch中的数据
echo ========================================
echo.

echo 1. 查看索引中的商品总数...
powershell -Command "$response = Invoke-WebRequest -Uri 'http://localhost:9200/pms/_count' -Method GET -UseBasicParsing; Write-Host $response.Content"
echo.

echo 2. 查看前5条商品数据...
powershell -Command "$response = Invoke-WebRequest -Uri 'http://localhost:9200/pms/_search?size=5&pretty' -Method GET -UseBasicParsing; Write-Host $response.Content"
echo.

echo 3. 测试搜索"手机"...
powershell -Command "$response = Invoke-WebRequest -Uri 'http://localhost:8081/esProduct/search?keyword=手机&pageNum=0&pageSize=5' -Method GET -UseBasicParsing; Write-Host $response.Content"
echo.

echo 4. 测试搜索"apple"（小写）...
powershell -Command "$response = Invoke-WebRequest -Uri 'http://localhost:8081/esProduct/search?keyword=apple&pageNum=0&pageSize=5' -Method GET -UseBasicParsing; Write-Host $response.Content"
echo.

echo ========================================
echo 检查完成！
echo ========================================
echo.
pause
