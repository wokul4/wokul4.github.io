---
title: DevOps 实战笔记 02：首次登录与 Linux 基础巡检
date: 2026-12-31 17:21:00
tags:
  - DevOps
  - Linux
  - Ubuntu
  - ECS
categories:
  - 技术文档
comments: true
description: 记录首次登录阿里云服务器、误进入智能运维助手的过程，以及 whoami、os-release、nproc、free、df 的真实巡检输出和分析。
---

上一篇：[DevOps 实战笔记 01：从零购买阿里云 ECS 实验服务器](/2026/12/31/devops-lab-01-aliyun-ecs/)。

今天完成服务器第一次登录和基础巡检。先不安装软件，目的是检查实际配置是否与购买时一致，了解系统还能提供多少资源。以下命令均为本次亲自执行，输出已去除服务器主机名等标识。

<!-- more -->

## 一、进入 Linux 终端

### 1. Workbench 与 Xshell 的选择

阿里云网页版 Workbench 不需要在本机安装 SSH 客户端，适合第一次连接。长期练习时准备使用 Xshell，进一步学习 SSH 密钥、安全组和远程管理。

在操作过程中还看到 Windows 本地安装 Workbench CLI 的命令：

```powershell
irm https://workbench-cli.oss-cn-hangzhou.aliyuncs.com/install.ps1 | iex
```

这条命令的作用是下载并执行安装脚本。它并不是登录 Linux 的命令。Workbench CLI 可以用于远程执行和文件传输，后续自动化运维时再考虑安装，本次不需要先安装它。

以后遇到类似 `下载脚本 | 执行脚本` 的写法，要先核对来源，不能把陌生脚本直接交给解释器执行。

### 2. 遇到的问题：误进入智能运维助手

首次操作时，看到的不是 Linux shell，而是阿里云 ECS Workbench Intelligent O&M Assistant 的英文欢迎提示。这是用于自然语言运维的智能助手界面，不是本次要练习的命令行。

当时没有认出两个界面的区别。

解决办法：切换到真正的终端，看到 shell 提示符后再输入命令。

```text
root@<hostname>:~#
```

随后运行 `whoami` 成功得到结果，证明已经可以执行 Linux 命令。

## 二、基础巡检

### 1. 查看当前用户

执行：

```bash
whoami
```

实际输出：

```text
root
```

`root` 是 Linux 超级管理员。系统管理时权限足够，但删除文件或修改系统配置的命令也会直接生效。后续计划使用普通账户和 sudo 权限练习最小权限操作。

### 2. 查看系统版本

执行：

```bash
cat /etc/os-release
```

实际输出中的主要字段：

```text
PRETTY_NAME="Ubuntu 24.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.5 LTS (Noble Numbat)"
VERSION_CODENAME=noble
ID=ubuntu
ID_LIKE=debian
```

其中 `cat` 用来读取文件内容。`/etc/os-release` 记录系统发行版信息。购买时选择的是 Ubuntu 24.04 LTS，实际运行的 24.04.5 LTS 与之对应。

### 3. 查看 CPU 核数

执行：

```bash
nproc
```

实际输出：

```text
2
```

说明命令当前可用的逻辑处理器数量为 2，与购买规格中的 2 vCPU 一致。注意这不表示拥有两颗独享物理 CPU。

### 4. 查看内存状态

执行：

```bash
free -h
```

实际输出：

```text
               total        used        free      shared  buff/cache   available
Mem:           1.7Gi       387Mi       974Mi       2.5Mi       531Mi       1.3Gi
Swap:          4.0Gi          0B       4.0Gi
```

几个常用字段：

| 字段 | 含义 |
| --- | --- |
| total | 系统识别的可用物理内存总量 |
| used | 已使用的内存 |
| free | 当前完全空闲的内存 |
| buff/cache | 内核缓冲区和缓存使用的内存 |
| available | 估算不需交换即可供新程序使用的内存 |

查看服务器还能运行多少程序时，`available` 通常比单看 `free` 更有参考价值，因为缓存并非全部不可回收。

本次系统报告 1.7 GiB，而购买规格为 2 GiB。虚拟机及内核等预留内存可能造成差异，不能仅凭这一项判定服务器少配了内存。

还有一点：服务器已经存在 4 GiB 的 Swap，当前未使用。暂时不需要再创建 Swap。Swap 使用的是磁盘空间，并不能把这台机器视为拥有额外 4 GiB 的物理内存。

### 5. 查看磁盘空间

执行：

```bash
df -h
```

实际输出：

```text
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           175M  1.1M  174M   1% /run
efivarfs        256K  6.6K  245K   3% /sys/firmware/efi/efivars
/dev/vda3        40G  6.3G   31G  17% /
tmpfs           871M     0  871M   0% /dev/shm
tmpfs           5.0M     0  5.0M   0% /run/lock
/dev/vda2       197M  6.2M  191M   4% /boot/efi
tmpfs           175M   12K  175M   1% /run/user/0
```

重点看挂载在根目录 `/` 的文件系统 `/dev/vda3`：40G 总量、6.3G 已用、31G 可用，使用率 17%。这与购买的 40 GiB 系统盘规格对应。文件系统保留空间、单位和舍入可能使总量与已用加可用的数字不完全相等。

其他 `tmpfs` 是内存文件系统，不能把这些行的容量加起来当成额外硬盘。

## 三、巡检结论

| 资源 | 购买配置 | 实测结果 |
| --- | --- | --- |
| 操作系统 | Ubuntu 24.04 LTS | Ubuntu 24.04.5 LTS |
| CPU | 2 vCPU | 2 |
| 内存 | 2 GiB | 系统显示 1.7 GiB，可用 1.3 GiB |
| Swap | 未单独配置 | 4 GiB，未使用 |
| 系统盘 | 40 GiB | 根文件系统 40G，使用率 17% |

已成功进入 Linux 终端，基础配置检查通过，当前资源足以开始轻量级实验。

下一步学习系统运行时间、服务状态、进程、端口和日志。暂不急着安装 Docker 或 Kubernetes，先能够判断服务器状态、区分问题所在的层次。

## 参考资料

- [阿里云：使用 Workbench 登录 Linux 实例](https://help.aliyun.com/zh/ecs/user-guide/connect-to-a-linux-instance-by-using-a-password-or-key)
- [阿里云：安装 Workbench CLI 与配置访问凭证](https://help.aliyun.com/zh/ecs/user-guide/install-and-configure-workbench-cli-credentials)
