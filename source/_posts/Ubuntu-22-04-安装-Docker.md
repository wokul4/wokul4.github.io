---
title: Ubuntu 22.04 安装 Docker
date: 2026-05-01 20:00:00
tags:
  - Docker
  - Ubuntu
  - Linux
categories:
  - 技术文档
comments: true
description: 记录 Ubuntu 22.04 安装 Docker、配置用户组、配置国内镜像加速器和验证 Docker 是否可用的过程。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/Limelight%20Lemonade%20Jam陽見恵凪%20(2).jpg') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"记录一下 Ubuntu 22.04 安装 Docker 的完整过程。"</p>

这篇文章记录在 Ubuntu 22.04 上安装 Docker Engine 的过程，包括添加官方 GPG 密钥、配置 APT 仓库、安装 Docker、配置用户组、设置国内镜像加速器，以及最后的验证步骤。

</section>

</div>

<!-- more -->

## 一、环境说明

本文环境：

```bash
Ubuntu 22.04 LTS
Docker Engine
APT 安装方式
```

建议先确认系统版本：

```bash
lsb_release -a
```

查看内核信息：

```bash
uname -a
```

---

## 二、卸载旧版本 Docker

如果系统之前安装过 Ubuntu 软件源里的 Docker，建议先卸载，避免和 Docker 官方源冲突。

```bash
sudo apt remove -y docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc
```

如果提示某些包不存在，可以忽略。

---

## 三、安装必要依赖

先更新软件源：

```bash
sudo apt update
```

安装证书和 curl：

```bash
sudo apt install -y ca-certificates curl
```

创建 APT keyrings 目录：

```bash
sudo install -m 0755 -d /etc/apt/keyrings
```

---

## 四、添加 Docker 官方 GPG 密钥

下载 Docker 官方 GPG key：

```bash
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
```

赋予可读权限：

```bash
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

---

## 五、添加 Docker 官方 APT 仓库

添加 Docker 官方仓库：

```bash
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

更新软件源：

```bash
sudo apt update
```

---

## 六、安装 Docker

安装 Docker Engine、Docker CLI、containerd、Buildx 和 Compose 插件：

```bash
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

查看 Docker 版本：

```bash
docker --version
```

查看 Docker Compose 版本：

```bash
docker compose version
```

---

## 七、启动并设置开机自启

启动 Docker：

```bash
sudo systemctl start docker
```

设置 Docker 开机自启：

```bash
sudo systemctl enable docker
```

同时设置 containerd 开机自启：

```bash
sudo systemctl enable containerd
```

查看 Docker 状态：

```bash
sudo systemctl status docker
```

---

## 八、验证 Docker 是否安装成功

运行官方测试镜像：

```bash
sudo docker run hello-world
```

如果输出类似：

```text
Hello from Docker!
```

说明 Docker 已经可以正常运行。

---

## 九、创建 docker 用户组

如果不想每次运行 Docker 命令都加 `sudo`，可以把当前用户加入 `docker` 组。

创建 docker 组：

```bash
sudo groupadd docker
```

如果提示：

```text
groupadd: group 'docker' already exists
```

说明这个组已经存在，可以继续下一步。

将当前用户加入 docker 组：

```bash
sudo usermod -aG docker $USER
```

刷新用户组：

```bash
newgrp docker
```

或者直接退出当前终端，重新登录系统。

验证是否可以免 sudo 运行 Docker：

```bash
docker run hello-world
```

> 注意：加入 `docker` 组之后，该用户实际上拥有较高权限。个人开发环境通常问题不大，但服务器环境要谨慎。

---

## 十、配置国内镜像加速器

创建 Docker 配置目录：

```bash
sudo mkdir -p /etc/docker
```

编辑 Docker daemon 配置：

```bash
sudo nano /etc/docker/daemon.json
```

写入以下内容：

```json
{
  "registry-mirrors": [
    "https://hub.rat.dev",
    "https://docker.1panel.live",
    "https://docker.m.daocloud.io",
    "https://dockerproxy.com",
    "https://docker.mirrors.ustc.edu.cn",
    "https://docker.nju.edu.cn",
    "https://iju9kaj2.mirror.aliyuncs.com",
    "http://hub-mirror.c.163.com"
  ]
}
```

保存后重新加载配置：

```bash
sudo systemctl daemon-reload
```

重启 Docker：

```bash
sudo systemctl restart docker
```

查看镜像加速器是否生效：

```bash
docker info
```

在输出中查找：

```text
Registry Mirrors
```

如果能看到你配置的镜像地址，说明配置成功。

---

## 十一、清华 TUNA Docker CE 软件源

清华 TUNA 镜像站提供 Docker CE 软件仓库镜像，可以作为 Docker 软件包下载源参考：

```text
https://mirrors.tuna.tsinghua.edu.cn/#
```

Docker CE 帮助页：

```text
https://mirrors.tuna.tsinghua.edu.cn/help/docker-ce/
```

需要注意的是，TUNA 的 Docker CE 镜像主要用于加速 Docker 软件包安装，不等同于 Docker Hub 镜像加速器。

如果想使用 TUNA 的 Docker CE 软件源，需要把 APT 源中的：

```text
https://download.docker.com
```

替换为：

```text
https://mirrors.tuna.tsinghua.edu.cn/docker-ce
```

不过一般情况下，保持 Docker 官方源，再单独配置 Docker Hub 镜像加速器即可。

---

## 十二、常用 Docker 命令

查看 Docker 信息：

```bash
docker info
```

查看 Docker 版本：

```bash
docker version
```

查看本地镜像：

```bash
docker images
```

查看运行中的容器：

```bash
docker ps
```

查看所有容器：

```bash
docker ps -a
```

拉取镜像：

```bash
docker pull nginx
```

运行一个 nginx 容器：

```bash
docker run -d --name nginx-test -p 8080:80 nginx
```

访问：

```text
http://服务器IP:8080
```

停止容器：

```bash
docker stop nginx-test
```

删除容器：

```bash
docker rm nginx-test
```

删除镜像：

```bash
docker rmi nginx
```

---

## 十三、常见问题

### 1. docker 命令提示 permission denied

一般是当前用户还没有加入 `docker` 组，或者加入后没有重新登录。

可以执行：

```bash
groups
```

查看当前用户是否在 `docker` 组中。

如果不在，重新执行：

```bash
sudo usermod -aG docker $USER
newgrp docker
```

### 2. docker 服务没有启动

查看状态：

```bash
sudo systemctl status docker
```

启动服务：

```bash
sudo systemctl start docker
```

### 3. 镜像拉取很慢

检查 `/etc/docker/daemon.json` 是否配置了 `registry-mirrors`。

然后执行：

```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
docker info
```

### 4. apt update 报 Docker 源错误

可以检查 Docker 源文件：

```bash
cat /etc/apt/sources.list.d/docker.sources
```

检查 GPG key 是否存在：

```bash
ls -l /etc/apt/keyrings/docker.asc
```

---

## 十四、完整命令汇总

```bash
# 1. 卸载旧版本
sudo apt remove -y docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc

# 2. 安装依赖
sudo apt update
sudo apt install -y ca-certificates curl

# 3. 添加 GPG key
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 4. 添加 Docker APT 仓库
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# 5. 安装 Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 6. 启动服务
sudo systemctl start docker
sudo systemctl enable docker
sudo systemctl enable containerd

# 7. 验证
sudo docker run hello-world

# 8. 配置免 sudo
sudo groupadd docker
sudo usermod -aG docker $USER
newgrp docker

# 9. 再次验证
docker run hello-world
```

---

## 十五、总结

这次主要完成了 Ubuntu 22.04 上 Docker 的安装和基础配置：

- 添加 Docker 官方 GPG 密钥；
- 添加 Docker 官方 APT 仓库；
- 安装 Docker Engine、CLI、containerd、Buildx 和 Compose 插件；
- 配置 docker 用户组；
- 配置国内镜像加速器；
- 使用 `hello-world` 验证 Docker 是否可用。

后续如果要部署 Web 服务、数据库、反向代理或 WordPress，Docker 会是一个比较方便的基础环境。
