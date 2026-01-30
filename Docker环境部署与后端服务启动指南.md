# Docker环境部署与后端服务启动指南

## 📋 概述

本指南将帮助你使用Docker统一部署所有中间件服务，然后详细说明如何启动所有后端服务模块。

---

## 🐳 第一步：使用Docker部署中间件服务

### 1.1 前置要求

- 安装Docker Desktop for Windows
- 确保Docker Desktop正在运行
- 确保端口未被占用：3306, 6379, 27017, 5672, 15672, 9200, 9300, 5601, 9000, 9001

### 1.2 启动Docker服务

在项目根目录（`e:\ysys`）执行：

```bash
# 启动所有中间件服务
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志（如果需要）
docker-compose logs -f
```

### 1.3 验证服务启动

#### MySQL
```bash
# 检查MySQL是否运行
docker exec -it mall-mysql mysql -uroot -proot -e "SELECT VERSION();"

# 导入数据库（如果还没有导入）
# 方式1：使用Navicat等工具连接 localhost:3306，用户名root，密码root，导入mall/document/sql/mall.sql
# 方式2：使用命令行
docker exec -i mall-mysql mysql -uroot -proot < mall/document/sql/mall.sql
```

#### Redis
```bash
# 检查Redis是否运行
docker exec -it mall-redis redis-cli ping
# 应该返回：PONG
```

#### MongoDB
```bash
# 检查MongoDB是否运行
docker exec -it mall-mongo mongosh --eval "db.version()"
```

#### RabbitMQ
```bash
# 检查RabbitMQ是否运行
docker exec -it mall-rabbitmq rabbitmq-diagnostics ping

# 访问管理界面：http://localhost:15672
# 用户名：mall
# 密码：mall
```

**重要：配置RabbitMQ虚拟主机**

RabbitMQ容器启动后，需要配置虚拟主机。有两种方式：

#### 方式1：使用初始化脚本（推荐）

```bash
# 在项目根目录执行
init-rabbitmq.bat
```

#### 方式2：手动配置

```bash
# 进入RabbitMQ容器
docker exec -it mall-rabbitmq bash

# 创建虚拟主机
rabbitmqctl add_vhost /mall

# 创建用户（如果不存在）
rabbitmqctl add_user mall mall

# 设置权限
rabbitmqctl set_permissions -p /mall mall ".*" ".*" ".*"

# 设置用户标签
rabbitmqctl set_user_tags mall administrator
```

#### 方式3：通过管理界面配置

访问管理界面 http://localhost:15672 进行配置：
1. 登录（用户名：mall，密码：mall）
2. 进入 "Virtual Hosts" 标签
3. 添加虚拟主机：`/mall`
4. 进入 "Users" 标签，给 `mall` 用户分配 `/mall` 虚拟主机的权限

#### Elasticsearch
```bash
# 检查Elasticsearch是否运行
curl http://localhost:9200

# 应该返回JSON格式的集群信息
```

#### MinIO（可选）
- 访问控制台：http://localhost:9001
- 用户名：minioadmin
- 密码：minioadmin
- 创建存储桶：`mall`

### 1.4 停止服务（如需要）

```bash
# 停止所有服务
docker-compose stop

# 停止并删除容器
docker-compose down

# 停止并删除容器和卷（会删除数据）
docker-compose down -v
```

---

## 🔧 第二步：配置后端服务连接

### 2.1 配置mall-admin模块

编辑文件：`mall/mall-admin/src/main/resources/application-dev.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mall?useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai&useSSL=false
    username: root
    password: root
  redis:
    host: localhost
    database: 0
    port: 6379
    password: # 无密码
    timeout: 300ms
```

### 2.2 配置mall-portal模块

编辑文件：`mall/mall-portal/src/main/resources/application-dev.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mall?useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai&useSSL=false
    username: root
    password: root
  data:
    mongodb:
      host: localhost
      port: 27017
      database: mall-port
  redis:
    host: localhost
    database: 0
    port: 6379
    password: # 无密码
    timeout: 300ms
  rabbitmq:
    host: localhost
    port: 5672
    virtual-host: /mall
    username: mall
    password: mall
```

### 2.3 配置mall-search模块

编辑文件：`mall/mall-search/src/main/resources/application-dev.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mall?useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai&useSSL=false
    username: root
    password: root
  elasticsearch:
    uris: localhost:9200
```

---

## 🚀 第三步：编译后端项目

在项目根目录执行：

```bash
cd mall

# 清理并编译所有模块（跳过测试）
mvn clean install -DskipTests

# 如果编译成功，应该看到 BUILD SUCCESS
```

**注意**：首次编译可能需要较长时间下载依赖，请耐心等待。

---

## 📦 第四步：启动后端服务（按顺序）

### 4.1 启动顺序说明

后端服务之间存在依赖关系，建议按以下顺序启动：

1. **mall-admin**（后台管理系统接口）- 端口 8080
2. **mall-portal**（前台商城系统接口）- 端口 8085
3. **mall-search**（商品搜索系统）- 端口 8081

### 4.2 启动mall-admin模块

#### 方式1：使用IDEA启动（推荐）

1. 打开IDEA，导入`mall`项目（Maven项目）
2. 等待IDEA自动下载依赖和索引
3. 找到 `mall-admin/src/main/java/com/macro/mall/MallAdminApplication.java`
4. 右键 -> Run 'MallAdminApplication'
5. 等待启动完成，看到类似以下日志：
   ```
   Started MallAdminApplication in X.XXX seconds
   ```

#### 方式2：使用Maven命令启动

```bash
cd mall/mall-admin
mvn spring-boot:run
```

#### 验证启动

- 访问Swagger文档：http://localhost:8080/swagger-ui/index.html
- 应该能看到API文档界面

**默认管理员账号**（从数据库查询）：
- 用户名：`admin`
- 密码：`macro123`（常见默认密码，请查看数据库`ums_admin`表确认）

### 4.3 启动mall-portal模块

#### 方式1：使用IDEA启动

1. 找到 `mall-portal/src/main/java/com/macro/mall/portal/MallPortalApplication.java`
2. 右键 -> Run 'MallPortalApplication'
3. 等待启动完成

#### 方式2：使用Maven命令启动

```bash
cd mall/mall-portal
mvn spring-boot:run
```

#### 验证启动

- 访问Swagger文档：http://localhost:8085/swagger-ui/index.html
- 应该能看到API文档界面

### 4.4 启动mall-search模块

**重要**：启动前需要先导入商品数据到Elasticsearch！

#### 方式1：使用IDEA启动

1. 找到 `mall-search/src/main/java/com/macro/mall/search/MallSearchApplication.java`
2. 右键 -> Run 'MallSearchApplication'
3. 等待启动完成

#### 方式2：使用Maven命令启动

```bash
cd mall/mall-search
mvn spring-boot:run
```

#### 导入商品数据到Elasticsearch

启动成功后，需要调用接口导入商品数据：

```bash
# 使用curl命令
curl -X POST http://localhost:8081/esProduct/importAll

# 或者使用Postman
# POST http://localhost:8081/esProduct/importAll
```

**注意**：
- 如果导入失败，可能需要先清空Elasticsearch中的数据
- 清空命令：`curl -X DELETE http://localhost:9200/pms_product`

#### 验证启动

- 访问Swagger文档：http://localhost:8081/swagger-ui/index.html
- 测试搜索接口：`GET http://localhost:8081/esProduct/search?keyword=手机`

---

## 🔍 第五步：验证所有服务

### 5.1 检查服务状态

| 服务 | 端口 | 验证地址 | 说明 |
|------|------|----------|------|
| MySQL | 3306 | - | 数据库服务 |
| Redis | 6379 | - | 缓存服务 |
| MongoDB | 27017 | - | NoSQL数据库 |
| RabbitMQ | 5672 | http://localhost:15672 | 消息队列 |
| Elasticsearch | 9200 | http://localhost:9200 | 搜索引擎 |
| Kibana | 5601 | http://localhost:5601 | ES可视化工具 |
| MinIO | 9000/9001 | http://localhost:9001 | 对象存储 |
| mall-admin | 8080 | http://localhost:8080/swagger-ui/index.html | 后台管理API |
| mall-portal | 8085 | http://localhost:8085/swagger-ui/index.html | 前台商城API |
| mall-search | 8081 | http://localhost:8081/swagger-ui/index.html | 搜索服务API |

### 5.2 测试API接口

#### 测试mall-admin接口

```bash
# 测试登录接口
curl -X POST http://localhost:8080/admin/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"macro123"}'
```

#### 测试mall-portal接口

```bash
# 测试首页内容
curl http://localhost:8085/home/content

# 测试商品列表
curl http://localhost:8085/product/list?pageNum=1&pageSize=10
```

#### 测试mall-search接口

```bash
# 测试商品搜索
curl "http://localhost:8081/esProduct/search?keyword=手机"
```

---

## 🐛 常见问题排查

### 1. 服务启动失败

#### MySQL连接失败
- 检查MySQL容器是否运行：`docker ps | grep mysql`
- 检查端口是否被占用：`netstat -ano | findstr 3306`
- 检查数据库是否已创建：`docker exec -it mall-mysql mysql -uroot -proot -e "SHOW DATABASES;"`

#### Redis连接失败
- 检查Redis容器是否运行：`docker ps | grep redis`
- 测试连接：`docker exec -it mall-redis redis-cli ping`

#### Elasticsearch连接失败
- 检查ES容器是否运行：`docker ps | grep elasticsearch`
- 检查ES健康状态：`curl http://localhost:9200/_cluster/health`
- 如果ES启动失败，可能是内存不足，尝试增加Docker Desktop的内存分配

#### RabbitMQ连接失败
- 检查RabbitMQ容器是否运行：`docker ps | grep rabbitmq`
- 检查虚拟主机是否创建：访问 http://localhost:15672 查看
- 确认用户名密码：mall/mall

### 2. 端口冲突

如果端口被占用，可以：

**方式1**：修改docker-compose.yml中的端口映射
```yaml
ports:
  - "3307:3306"  # 将MySQL端口改为3307
```

**方式2**：停止占用端口的服务
```bash
# Windows查看端口占用
netstat -ano | findstr 3306

# 结束进程（替换PID为实际进程ID）
taskkill /PID <PID> /F
```

### 3. 编译失败

- 检查JDK版本：`java -version`（应该是1.8）
- 检查Maven配置：`mvn -version`
- 清理Maven缓存：`mvn clean`
- 检查网络连接，可能需要配置Maven镜像源

### 4. 数据导入问题

#### MySQL数据未导入
```bash
# 手动导入
docker exec -i mall-mysql mysql -uroot -proot < mall/document/sql/mall.sql
```

#### Elasticsearch数据导入失败
- 确保mall-admin服务已启动（商品数据来自mall-admin）
- 检查Elasticsearch是否正常运行
- 尝试先清空ES数据再导入

---

## 📝 启动脚本（可选）

为了方便启动，可以创建启动脚本：

### Windows批处理脚本：`start-backend.bat`

```batch
@echo off
echo 正在启动后端服务...

echo [1/3] 启动mall-admin...
start "mall-admin" cmd /k "cd mall\mall-admin && mvn spring-boot:run"

timeout /t 10 /nobreak

echo [2/3] 启动mall-portal...
start "mall-portal" cmd /k "cd mall\mall-portal && mvn spring-boot:run"

timeout /t 10 /nobreak

echo [3/3] 启动mall-search...
start "mall-search" cmd /k "cd mall\mall-search && mvn spring-boot:run"

echo 所有服务启动完成！
echo mall-admin: http://localhost:8080/swagger-ui/index.html
echo mall-portal: http://localhost:8085/swagger-ui/index.html
echo mall-search: http://localhost:8081/swagger-ui/index.html
pause
```

---

## 🎯 总结

### 完整启动流程

1. ✅ 启动Docker服务：`docker-compose up -d`
2. ✅ 验证中间件服务运行正常
3. ✅ 配置后端服务连接信息
4. ✅ 编译后端项目：`mvn clean install -DskipTests`
5. ✅ 启动mall-admin（端口8080）
6. ✅ 启动mall-portal（端口8085）
7. ✅ 启动mall-search（端口8081）
8. ✅ 导入Elasticsearch数据
9. ✅ 验证所有服务正常运行

### 服务访问地址

- **后台管理API**：http://localhost:8080/swagger-ui/index.html
- **前台商城API**：http://localhost:8085/swagger-ui/index.html
- **搜索服务API**：http://localhost:8081/swagger-ui/index.html
- **RabbitMQ管理界面**：http://localhost:15672（mall/mall）
- **Kibana**：http://localhost:5601
- **MinIO控制台**：http://localhost:9001（minioadmin/minioadmin）

现在所有后端服务都已启动，可以开始体验完整的电商系统功能了！
