---
title: Ubuntu 22.04 安装 Jitsi Meet
date: 2026-05-04 22:00:00
tags:
  - Jitsi Meet
  - Ubuntu
  - WebRTC
  - 视频会议
categories:
  - 技术文档
comments: true
description: 记录在 Ubuntu 22.04 上安装 Jitsi Meet、配置主机名、证书、防火墙和 Let's Encrypt 的过程。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/在月之彼岸邂逅圣衣良.jpg') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"记录一次 Ubuntu 22.04 上部署 Jitsi Meet 视频会议服务的过程。"</p>

这篇文章记录在 Ubuntu 22.04 上安装 Jitsi Meet 的过程，包括系统准备、添加 Jitsi 仓库、安装 Jitsi Meet、填写主机名、选择 SSL 证书方式、防火墙配置，以及后续替换为 Let's Encrypt 证书的操作。

</section>

</div>

<!-- more -->

## 一、环境说明

本次部署环境：

```text
系统：Ubuntu 22.04
服务：Jitsi Meet
用途：自建视频会议服务
测试 IP：192.168.126.130
生产域名示例：meet.example.com
```

Jitsi Meet 官方文档说明，Debian 11 或更新版本、Ubuntu 22.04 或更新版本在快速安装支持范围内。安装过程中需要使用 `sudo` 或 root 权限。

如果只是本地测试，可以直接使用服务器 IP，例如：

```text
192.168.126.130
```

如果是正式部署，建议使用域名，例如：

```text
meet.example.com
```

---

## 二、部署前准备

### 1. 更新系统

```bash
sudo apt update && sudo apt upgrade -y
```

### 2. 安装基础工具

```bash
sudo apt install -y wget curl gnupg2 apt-transport-https software-properties-common
```

### 3. 启用 universe 仓库

Jitsi 官方文档提到，在 Ubuntu 上需要确保 `universe` 仓库可用。

```bash
sudo add-apt-repository universe -y
sudo apt update
```

---

## 三、设置主机名

如果是生产环境，建议先设置服务器主机名。

例如域名是：

```text
meet.example.com
```

设置 hostname：

```bash
sudo hostnamectl set-hostname meet.example.com
```

编辑 hosts 文件：

```bash
sudo nano /etc/hosts
```

加入类似内容：

```text
127.0.0.1 localhost
192.168.126.130 meet.example.com
```

如果你只是本地测试，也可以直接使用 IP，不一定要设置域名。

测试 hostname：

```bash
hostname
```

---

## 四、添加 Jitsi 软件仓库

### 1. 添加 Jitsi GPG key

Jitsi 官方仓库说明推荐把 key 转成 keyring 文件，然后通过 `signed-by` 引用。

```bash
curl https://download.jitsi.org/jitsi-key.gpg.key | sudo sh -c 'gpg --dearmor > /usr/share/keyrings/jitsi-keyring.gpg'
```

### 2. 添加 Jitsi APT 仓库

```bash
echo 'deb [signed-by=/usr/share/keyrings/jitsi-keyring.gpg] https://download.jitsi.org stable/' | sudo tee /etc/apt/sources.list.d/jitsi-stable.list > /dev/null
```

### 3. 更新软件源

```bash
sudo apt update
```

---

## 五、配置防火墙

如果服务器启用了 UFW，需要放行 Jitsi Meet 使用的端口。

Jitsi 官方文档列出的常用端口包括：`80/tcp`、`443/tcp`、`10000/udp`、`22/tcp`，以及可选的 `3478/udp` 和 `5349/tcp`。

```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 10000/udp
sudo ufw allow 22/tcp
sudo ufw allow 3478/udp
sudo ufw allow 5349/tcp
```

启用 UFW：

```bash
sudo ufw enable
```

查看防火墙状态：

```bash
sudo ufw status verbose
```

如果你是在虚拟机或内网测试，云厂商安全组、防火墙和路由器端口转发也要对应放行。

---

## 六、安装 Jitsi Meet

安装 Jitsi Meet：

```bash
sudo apt install -y jitsi-meet
```

Jitsi 官方说明，安装时会提示输入 Jitsi Meet 实例的 hostname；如果有域名，建议输入完整域名，如果是静态 IP 测试，也可以输入机器 IP。

---

## 七、安装时的主机名填写

安装过程中会出现提示：

```text
Enter the hostname of the Jitsi Meet instance (e.g., meet.example.com):
```

### 本地测试

如果没有域名，可以直接输入服务器 IP：

```text
192.168.126.130
```

注意：

- 使用 IP 可以用于本地测试；
- 使用 IP + 自签名证书时，浏览器会提示不安全；
- 部分浏览器功能可能受 HTTPS 信任状态影响；
- 手机 App 通常更依赖可信证书，自签名证书可能导致连接失败。

### 生产环境

如果有域名，建议输入已经解析到服务器 IP 的域名：

```text
meet.example.com
```

正式环境推荐使用域名 + 受信任的 HTTPS 证书。

---

## 八、SSL 证书选择

安装时会出现类似提示：

```text
Choose how to generate SSL certificates:
1) Generate a new self-signed certificate (for testing)
2) I want to use my own certificate
```

### 选项 1：自签名证书

适合：

```text
本地测试
内网测试
临时开发环境
```

特点：

- 浏览器访问会提示不安全；
- Chrome 等浏览器可能需要手动忽略风险；
- 移动端 App 可能无法正常连接；
- 不适合生产环境。

Jitsi 官方文档也说明，自签名证书会导致浏览器警告，并且移动 App 需要受信任 CA 签发的有效证书。

### 选项 2：使用自己的证书

适合：

```text
生产环境
公网域名
正式服务
```

如果已经准备好证书，可以选择此项。

如果还没有准备好证书，也可以先使用自签名证书，安装完成后再替换为 Let's Encrypt。

---

## 九、访问 Jitsi Meet

安装完成后，在浏览器访问：

```text
https://192.168.126.130
```

或者：

```text
https://meet.example.com
```

如果使用自签名证书，浏览器会提示不安全，需要手动继续访问。

进入页面后，可以创建一个会议房间测试：

```text
test-room
```

测试内容：

- 摄像头是否可用；
- 麦克风是否可用；
- 两个客户端是否可以加入同一个房间；
- 是否能正常看到对方画面；
- 是否能正常听到声音。

Jitsi 官方文档建议确认可以创建会议，并且其他参与者也能加入会议。

---

## 十、后续替换为 Let's Encrypt 证书

如果正式部署，建议使用 Let's Encrypt。

前提：

- 有域名；
- 域名 A 记录已经解析到服务器公网 IP；
- 服务器 80 和 443 端口可访问；
- 防火墙和云安全组已放行。

运行 Jitsi 自带脚本：

```bash
sudo /usr/share/jitsi-meet/scripts/install-letsencrypt-cert.sh
```

脚本会要求输入邮箱：

```text
Enter your email and press [ENTER]:
```

输入自己的邮箱即可。

例如：

```text
admin@example.com
```

完成后重新访问：

```text
https://meet.example.com
```

如果证书正常，浏览器地址栏应该不再提示不安全。

---

## 十一、检查服务状态

查看 Jitsi 相关服务：

```bash
systemctl status jicofo
systemctl status jitsi-videobridge2
systemctl status prosody
```

如果使用 Nginx，还可以查看：

```bash
systemctl status nginx
```

查看端口监听：

```bash
sudo ss -tulnp
```

查看 Jitsi 日志：

```bash
sudo tail -f /var/log/jitsi/jvb.log
sudo tail -f /var/log/jitsi/jicofo.log
sudo tail -f /var/log/prosody/prosody.log
```

Jitsi 官方文档也列出了这些日志文件用于排错。

---

## 十二、常见问题

### 1. 浏览器提示证书不安全

如果使用的是自签名证书，这是正常现象。

解决方式：

- 本地测试：手动继续访问；
- 生产环境：使用 Let's Encrypt；
- 不建议长期使用自签名证书对外提供服务。

---

### 2. 无法打开页面

检查服务状态：

```bash
systemctl status nginx
systemctl status jicofo
systemctl status jitsi-videobridge2
systemctl status prosody
```

检查端口：

```bash
sudo ss -tulnp | grep -E '80|443|10000'
```

检查防火墙：

```bash
sudo ufw status verbose
```

---

### 3. 能打开页面，但其他人加入后没有声音或画面

通常是防火墙、NAT 或 UDP 端口问题。

重点检查：

```text
10000/udp
443/tcp
5349/tcp
3478/udp
```

如果服务器在 NAT 后面，需要在路由器或云安全组中转发端口。Jitsi 官方文档也提示，如果参与者不能互相看到或听到，需要检查防火墙和 NAT 规则。

---

### 4. 安装时 hostname 填错了

可以重新配置相关包：

```bash
sudo dpkg-reconfigure jitsi-meet-web-config
```

也可以检查配置文件：

```bash
ls /etc/jitsi/meet/
```

配置文件通常类似：

```text
meet.example.com-config.js
```

---

### 5. 想限制谁能创建会议

默认情况下，只要能访问你的 Jitsi Meet 服务，用户就可以创建会议。Jitsi 官方文档说明，如果服务器对公网开放，任何能访问的人都可以开始会议；如果想限制会议创建者，需要配置 secure domain。

这部分属于进阶配置，可以后续单独整理。

---

## 十三、卸载 Jitsi Meet

如果需要卸载，可以执行：

```bash
sudo apt purge jigasi jitsi-meet jitsi-meet-web-config jitsi-meet-prosody jitsi-meet-turnserver jitsi-meet-web jicofo jitsi-videobridge2
```

清理不再需要的包：

```bash
sudo apt autoremove -y
```

删除 Jitsi 仓库：

```bash
sudo rm -f /etc/apt/sources.list.d/jitsi-stable.list
sudo rm -f /usr/share/keyrings/jitsi-keyring.gpg
sudo apt update
```

Jitsi 官方文档也提供了类似的 purge 卸载命令。

---

## 十四、完整命令汇总

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装基础工具
sudo apt install -y wget curl gnupg2 apt-transport-https software-properties-common

# 启用 universe 仓库
sudo add-apt-repository universe -y
sudo apt update

# 添加 Jitsi GPG key
curl https://download.jitsi.org/jitsi-key.gpg.key | sudo sh -c 'gpg --dearmor > /usr/share/keyrings/jitsi-keyring.gpg'

# 添加 Jitsi 仓库
echo 'deb [signed-by=/usr/share/keyrings/jitsi-keyring.gpg] https://download.jitsi.org stable/' | sudo tee /etc/apt/sources.list.d/jitsi-stable.list > /dev/null

# 更新软件源
sudo apt update

# 防火墙放行
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 10000/udp
sudo ufw allow 22/tcp
sudo ufw allow 3478/udp
sudo ufw allow 5349/tcp

# 安装 Jitsi Meet
sudo apt install -y jitsi-meet
```

安装过程中：

```text
hostname：
- 本地测试输入服务器 IP，例如 192.168.126.130
- 生产环境输入域名，例如 meet.example.com

SSL：
- 本地测试选择 Generate a new self-signed certificate
- 生产环境建议后续使用 Let's Encrypt
```

生产环境替换 Let's Encrypt：

```bash
sudo /usr/share/jitsi-meet/scripts/install-letsencrypt-cert.sh
```

---

## 十五、总结

这次主要完成了 Jitsi Meet 的基础部署：

- 更新系统；
- 安装基础依赖；
- 添加 Jitsi 官方仓库；
- 安装 Jitsi Meet；
- 配置 hostname；
- 选择自签名证书或后续替换 Let's Encrypt；
- 配置防火墙端口；
- 验证会议功能；
- 整理常见问题和卸载方式。

如果只是内网测试，使用 IP + 自签名证书即可。如果是正式对外使用，建议使用：

```text
域名 + Let's Encrypt + 防火墙规则 + secure domain
```

后续可以继续单独整理一篇：

```text
Jitsi Meet 开启登录认证和限制会议创建者
```
