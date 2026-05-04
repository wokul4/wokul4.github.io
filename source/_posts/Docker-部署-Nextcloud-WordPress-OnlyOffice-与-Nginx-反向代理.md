---
title: Docker 部署 Nextcloud、WordPress、OnlyOffice 与 Nginx 反向代理
date: 2026-05-04 20:00:00
tags:
  - Docker
  - Nextcloud
  - WordPress
  - OnlyOffice
  - Nginx
categories:
  - 技术文档
comments: true
description: 记录使用 Docker 部署 Nextcloud、WordPress、MySQL、OnlyOffice，并通过 Nginx 配置 HTTPS 反向代理的过程。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/与君共睹的梦境西崎由衣%20(2).jpg') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"用 Docker 把 Nextcloud、WordPress、OnlyOffice 和 Nginx 反向代理整理到一起。"</p>

这篇文章记录一次基于 Docker 的个人服务部署过程，主要包括 Nextcloud、MySQL、WordPress、OnlyOffice Document Server，以及 Nginx HTTPS 反向代理配置。

</section>

</div>

<!-- more -->

## 一、部署目标

本次目标是在一台 Ubuntu 服务器上部署：

- Nextcloud：个人网盘；
- MySQL 8.0：数据库；
- WordPress：博客 / 网站系统；
- OnlyOffice Document Server：在线文档服务；
- Nginx：反向代理和 HTTPS 入口。

端口规划：

| 服务 | 容器端口 | 宿主机端口 | 访问路径 |
|---|---:|---:|---|
| Nextcloud | 80 | 9001 | `/` |
| WordPress | 80 | 9002 | `/blog` |
| MySQL | 3306 | 3307 | 内部数据库 / 外部调试 |
| OnlyOffice | 80 | 9003 | `/onlyoffice` |
| Nginx | 80 / 443 | 80 / 443 | 对外入口 |

示例服务器 IP：

```text
192.168.0.110
```

如果你的服务器 IP 不同，后面所有 `192.168.0.110` 都要替换成你自己的 IP 或域名。

---

## 二、创建工作目录

先创建统一目录：

```bash
sudo mkdir -p /home/workSpace/nextcloud/data
sudo mkdir -p /home/workSpace/mysql/data
sudo mkdir -p /home/workSpace/wordpress/data
sudo mkdir -p /home/workSpace/onlyoffice/data
sudo mkdir -p /home/workSpace/onlyoffice/logs
```

修改目录权限：

```bash
sudo chown -R $USER:$USER /home/workSpace
```

OnlyOffice 目录给容器读写权限：

```bash
sudo chmod -R 775 /home/workSpace/onlyoffice
```

---

## 三、创建 Docker 网络

建议创建一个专用网络，让容器之间通过容器名通信。

```bash
docker network create web-stack
```

查看网络：

```bash
docker network ls
```

这样后续 WordPress 和 Nextcloud 可以直接连接 `mysql:3306`，不需要写宿主机 IP。

---

## 四、部署 MySQL 8.0

### 1. 拉取 MySQL 镜像

```bash
docker pull mysql:8.0
```

### 2. 启动 MySQL 容器

```bash
docker run -d \
  --name mysql \
  --network web-stack \
  --restart unless-stopped \
  -p 3307:3306 \
  -v /home/workSpace/mysql/data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=123456 \
  mysql:8.0
```

参数说明：

| 参数 | 说明 |
|---|---|
| `--name mysql` | 容器名称为 `mysql` |
| `--network web-stack` | 加入自定义 Docker 网络 |
| `--restart unless-stopped` | 容器异常退出或重启服务器后自动恢复 |
| `-p 3307:3306` | 宿主机 3307 映射到容器 3306 |
| `-v /home/workSpace/mysql/data:/var/lib/mysql` | 持久化 MySQL 数据 |
| `MYSQL_ROOT_PASSWORD=123456` | 设置 root 密码 |

> 注意：`123456` 只适合本地测试。正式环境应换成强密码。

### 3. 进入 MySQL 容器

```bash
docker exec -it mysql bash
```

### 4. 登录数据库

```bash
mysql -uroot -p
```

输入密码：

```text
123456
```

### 5. 创建数据库

创建 Nextcloud 数据库：

```sql
CREATE DATABASE nextcloud CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

创建 WordPress 数据库：

```sql
CREATE DATABASE wordpress CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

查看数据库：

```sql
SHOW DATABASES;
```

退出 MySQL：

```sql
exit;
```

退出容器：

```bash
exit
```

如果你在容器里想临时退出但保持会话，可以按：

```text
Ctrl + P，然后 Ctrl + Q
```

---

## 五、部署 Nextcloud

### 1. 拉取 Nextcloud 镜像

```bash
docker pull nextcloud
```

### 2. 启动 Nextcloud 容器

```bash
docker run -d \
  --name nextcloud \
  --network web-stack \
  --restart unless-stopped \
  -p 9001:80 \
  -v /home/workSpace/nextcloud/data:/var/www/html/data \
  -e MYSQL_HOST=mysql \
  -e MYSQL_DATABASE=nextcloud \
  -e MYSQL_USER=root \
  -e MYSQL_PASSWORD=123456 \
  nextcloud
```

参数说明：

| 参数 | 说明 |
|---|---|
| `--name nextcloud` | 容器名称为 `nextcloud` |
| `-p 9001:80` | 宿主机 9001 映射到容器 80 |
| `-v /home/workSpace/nextcloud/data:/var/www/html/data` | 持久化 Nextcloud 数据目录 |
| `MYSQL_HOST=mysql` | 通过 Docker 网络连接 MySQL 容器 |
| `MYSQL_DATABASE=nextcloud` | 使用 `nextcloud` 数据库 |
| `MYSQL_USER=root` | 数据库用户 |
| `MYSQL_PASSWORD=123456` | 数据库密码 |

访问：

```text
http://192.168.0.110:9001
```

---

## 六、部署 WordPress

### 1. 拉取 WordPress 镜像

```bash
docker pull wordpress:latest
```

### 2. 启动 WordPress 容器

```bash
docker run -d \
  --name wordpress \
  --network web-stack \
  --restart unless-stopped \
  -p 9002:80 \
  -v /home/workSpace/wordpress/data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql:3306 \
  -e WORDPRESS_DB_USER=root \
  -e WORDPRESS_DB_PASSWORD=123456 \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest
```

参数说明：

| 参数 | 说明 |
|---|---|
| `--name wordpress` | 容器名称为 `wordpress` |
| `-p 9002:80` | 宿主机 9002 映射到容器 80 |
| `-v /home/workSpace/wordpress/data:/var/www/html` | 持久化 WordPress 文件 |
| `WORDPRESS_DB_HOST=mysql:3306` | 连接 Docker 网络中的 MySQL |
| `WORDPRESS_DB_NAME=wordpress` | 使用 `wordpress` 数据库 |

访问：

```text
http://192.168.0.110:9002
```

---

## 七、安装 Nginx

### 1. 更新软件包

```bash
sudo apt update
```

### 2. 安装 Nginx

```bash
sudo apt install -y nginx
```

### 3. 查看版本

```bash
nginx -v
```

### 4. 设置开机自启

```bash
sudo systemctl enable nginx
```

---

## 八、创建证书目录和自签名证书

创建目录：

```bash
sudo mkdir -p /etc/nginx/certs
sudo mkdir -p /etc/nginx/conf.d
```

生成自签名证书：

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/nginx/certs/privkey.pem \
  -out /etc/nginx/certs/fullchain.pem \
  -subj "/CN=192.168.0.110"
```

> 自签名证书适合内网测试。正式环境建议使用域名和 Let's Encrypt 证书。

---

## 九、配置 Nginx 反向代理

编辑配置文件：

```bash
sudo nano /etc/nginx/conf.d/proxy.conf
```

写入：

```nginx
server {
    listen 80;
    server_name 192.168.0.110;

    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name 192.168.0.110;

    ssl_certificate /etc/nginx/certs/fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/privkey.pem;

    client_max_body_size 2G;

    # Nextcloud
    location / {
        proxy_pass http://127.0.0.1:9001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # WordPress
    location /blog/ {
        proxy_pass http://127.0.0.1:9002/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

测试配置：

```bash
sudo nginx -t
```

重启 Nginx：

```bash
sudo systemctl restart nginx
```

访问：

```text
https://192.168.0.110/
https://192.168.0.110/blog/
```

---

## 十、部署 OnlyOffice Document Server

### 1. 拉取镜像

```bash
docker pull onlyoffice/documentserver:latest
```

### 2. 启动 OnlyOffice 容器

```bash
docker run -d \
  --name onlyoffice \
  --network web-stack \
  --restart unless-stopped \
  -p 9003:80 \
  -v /home/workSpace/onlyoffice/data:/var/www/onlyoffice/Data \
  -v /home/workSpace/onlyoffice/logs:/var/log/onlyoffice \
  -e JWT_ENABLED=true \
  -e JWT_SECRET=123456 \
  onlyoffice/documentserver:latest
```

参数说明：

| 参数 | 说明 |
|---|---|
| `--name onlyoffice` | 容器名称为 `onlyoffice` |
| `-p 9003:80` | 宿主机 9003 映射到容器 80 |
| `JWT_ENABLED=true` | 启用 JWT |
| `JWT_SECRET=123456` | JWT 密钥 |

> 注意：`JWT_SECRET=123456` 只适合测试。正式环境请改成更复杂的随机字符串，并在 Nextcloud 的 OnlyOffice 插件里填入相同密钥。

访问测试：

```text
http://192.168.0.110:9003
```

---

## 十一、给 Nginx 添加 OnlyOffice 反向代理

再次编辑：

```bash
sudo nano /etc/nginx/conf.d/proxy.conf
```

在 443 的 `server` 块中添加：

```nginx
    # OnlyOffice
    location /onlyoffice/ {
        proxy_pass http://127.0.0.1:9003/;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";

        client_max_body_size 2G;
    }
```

完整结构类似：

```nginx
server {
    listen 443 ssl;
    server_name 192.168.0.110;

    ssl_certificate /etc/nginx/certs/fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/privkey.pem;

    client_max_body_size 2G;

    location / {
        proxy_pass http://127.0.0.1:9001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /blog/ {
        proxy_pass http://127.0.0.1:9002/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /onlyoffice/ {
        proxy_pass http://127.0.0.1:9003/;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";

        client_max_body_size 2G;
    }
}
```

测试配置：

```bash
sudo nginx -t
```

重启服务：

```bash
sudo systemctl restart nginx
```

访问：

```text
https://192.168.0.110/onlyoffice/
```

---

## 十二、Nextcloud 连接 OnlyOffice

进入 Nextcloud 后台：

```text
应用 → 搜索 OnlyOffice → 安装
```

然后进入：

```text
管理设置 → ONLYOFFICE
```

填写 Document Server 地址：

```text
https://192.168.0.110/onlyoffice/
```

JWT Secret 填写：

```text
123456
```

> 如果正式使用，建议把 `JWT_SECRET` 改成强随机字符串。

---

## 十三、常用检查命令

查看容器：

```bash
docker ps
```

查看所有容器：

```bash
docker ps -a
```

查看 Nextcloud 日志：

```bash
docker logs -f nextcloud
```

查看 WordPress 日志：

```bash
docker logs -f wordpress
```

查看 MySQL 日志：

```bash
docker logs -f mysql
```

查看 OnlyOffice 日志：

```bash
docker logs -f onlyoffice
```

进入 MySQL：

```bash
docker exec -it mysql bash
```

进入 Nextcloud：

```bash
docker exec -it nextcloud bash
```

重启容器：

```bash
docker restart nextcloud wordpress mysql onlyoffice
```

停止容器：

```bash
docker stop nextcloud wordpress mysql onlyoffice
```

---

## 十四、常见问题

### 1. WordPress 无法连接数据库

检查 WordPress 的数据库地址：

```bash
docker inspect wordpress | grep WORDPRESS_DB_HOST
```

如果使用了 Docker 网络，推荐写：

```text
mysql:3306
```

不要写宿主机 IP，除非你明确要从容器访问宿主机端口。

### 2. Nextcloud 无法连接数据库

检查 Nextcloud 容器是否和 MySQL 在同一个网络：

```bash
docker network inspect web-stack
```

确认 `nextcloud` 和 `mysql` 都在里面。

### 3. Nginx 配置错误

检查语法：

```bash
sudo nginx -t
```

查看服务状态：

```bash
sudo systemctl status nginx
```

查看日志：

```bash
sudo journalctl -u nginx -xe
```

### 4. OnlyOffice 打不开文档

检查三点：

1. OnlyOffice 容器是否运行：

```bash
docker ps | grep onlyoffice
```

2. Nginx 的 `/onlyoffice/` 代理是否正常：

```bash
curl -k https://192.168.0.110/onlyoffice/
```

3. Nextcloud 插件中的 JWT Secret 是否和容器的 `JWT_SECRET` 一致。

### 5. 自签名证书浏览器提示不安全

这是正常现象。自签名证书不是由受信任 CA 签发的，浏览器会提示风险。

正式环境建议使用：

```text
域名 + Let's Encrypt
```

---

## 十五、完整部署命令汇总

```bash
# 创建目录
sudo mkdir -p /home/workSpace/nextcloud/data
sudo mkdir -p /home/workSpace/mysql/data
sudo mkdir -p /home/workSpace/wordpress/data
sudo mkdir -p /home/workSpace/onlyoffice/data
sudo mkdir -p /home/workSpace/onlyoffice/logs
sudo chown -R $USER:$USER /home/workSpace
sudo chmod -R 775 /home/workSpace/onlyoffice

# 创建 Docker 网络
docker network create web-stack

# MySQL
docker pull mysql:8.0

docker run -d \
  --name mysql \
  --network web-stack \
  --restart unless-stopped \
  -p 3307:3306 \
  -v /home/workSpace/mysql/data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=123456 \
  mysql:8.0

# 创建数据库
docker exec -it mysql mysql -uroot -p123456 -e "CREATE DATABASE nextcloud CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
docker exec -it mysql mysql -uroot -p123456 -e "CREATE DATABASE wordpress CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
docker exec -it mysql mysql -uroot -p123456 -e "SHOW DATABASES;"

# Nextcloud
docker pull nextcloud

docker run -d \
  --name nextcloud \
  --network web-stack \
  --restart unless-stopped \
  -p 9001:80 \
  -v /home/workSpace/nextcloud/data:/var/www/html/data \
  -e MYSQL_HOST=mysql \
  -e MYSQL_DATABASE=nextcloud \
  -e MYSQL_USER=root \
  -e MYSQL_PASSWORD=123456 \
  nextcloud

# WordPress
docker pull wordpress:latest

docker run -d \
  --name wordpress \
  --network web-stack \
  --restart unless-stopped \
  -p 9002:80 \
  -v /home/workSpace/wordpress/data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql:3306 \
  -e WORDPRESS_DB_USER=root \
  -e WORDPRESS_DB_PASSWORD=123456 \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest

# OnlyOffice
docker pull onlyoffice/documentserver:latest

docker run -d \
  --name onlyoffice \
  --network web-stack \
  --restart unless-stopped \
  -p 9003:80 \
  -v /home/workSpace/onlyoffice/data:/var/www/onlyoffice/Data \
  -v /home/workSpace/onlyoffice/logs:/var/log/onlyoffice \
  -e JWT_ENABLED=true \
  -e JWT_SECRET=123456 \
  onlyoffice/documentserver:latest
```

---

## 十六、总结

这次部署过程主要完成了：

- 使用 Docker 部署 Nextcloud；
- 使用 MySQL 8.0 作为数据库；
- 使用 Docker 部署 WordPress；
- 使用 Nginx 做 HTTPS 反向代理；
- 使用自签名证书测试 HTTPS；
- 使用 Docker 部署 OnlyOffice Document Server；
- 将 OnlyOffice 通过 Nginx 暴露给 Nextcloud。

这套方案适合个人服务器测试和学习。如果要正式长期使用，后续还需要继续完善：

- 使用强密码；
- 使用独立数据库用户；
- 使用正式域名；
- 使用 Let's Encrypt 证书；
- 配置防火墙；
- 定期备份 `/home/workSpace` 数据目录；
- 避免把数据库端口暴露到公网。
