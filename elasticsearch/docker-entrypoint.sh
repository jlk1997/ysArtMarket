#!/usr/bin/env bash
set -e

# 检查 IK 插件是否已安装
if [ ! -d "/usr/share/elasticsearch/plugins/analysis-ik" ]; then
    echo "=========================================="
    echo "正在安装 IK 分词器插件..."
    echo "=========================================="
    # 使用官方新下载地址
    /usr/share/elasticsearch/bin/elasticsearch-plugin install --batch https://get.infini.cloud/elasticsearch/analysis-ik/7.17.3 || {
        echo "警告: IK 插件安装失败，将使用默认分析器"
        echo "提示: 可以手动安装: docker exec mall-elasticsearch elasticsearch-plugin install https://get.infini.cloud/elasticsearch/analysis-ik/7.17.3"
    }
    echo "IK 插件安装完成"
fi

# 执行原始的 Elasticsearch 启动命令
exec /usr/local/bin/docker-entrypoint.sh "$@"
