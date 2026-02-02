FROM docker.elastic.co/elasticsearch/elasticsearch:7.17.3

# 复制启动脚本并修复 Windows 换行符问题
COPY docker-entrypoint.sh /usr/local/bin/custom-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/custom-entrypoint.sh && \
    chmod +x /usr/local/bin/custom-entrypoint.sh

# 设置自定义入口点（使用 tini，与原始镜像保持一致）
ENTRYPOINT ["/bin/tini", "--", "/usr/local/bin/custom-entrypoint.sh"]
