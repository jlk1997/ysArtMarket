#!/bin/bash

echo "========================================"
echo "  导入商品数据到Elasticsearch"
echo "========================================"
echo ""

echo "正在导入商品数据..."
echo ""

response=$(curl -X POST http://localhost:8081/esProduct/importAll -w "\n%{http_code}")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

echo ""
echo "$body"
echo ""

echo "========================================"
if [ "$http_code" -eq 200 ]; then
    echo "导入成功！"
    echo ""
    echo "现在可以测试搜索功能了："
    echo "  http://localhost:8081/esProduct/search?keyword=apple"
else
    echo "导入失败，请检查："
    echo "  1. mall-search服务是否正在运行（端口8081）"
    echo "  2. Elasticsearch是否正常运行（端口9200）"
    echo "  3. 数据库连接是否正常"
fi
echo "========================================"
