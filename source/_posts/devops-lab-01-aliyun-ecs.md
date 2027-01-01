---
title: DevOps 实战笔记 01：阿里云 ECS 购买、登录与 Linux 巡检
date: 2026-12-31 17:08:00
updated: 2027-01-01 21:29:00
tags:
  - DevOps
  - 阿里云
  - ECS
  - Ubuntu
  - Linux
categories:
  - 技术文档
comments: true
description: 记录阿里云学生优惠购买 ECS、网络和安全组配置、首次登录及 Linux 基础巡检的实际操作。
---

## 一、购买 ECS

通过 [阿里云 ECS 控制台](https://ecs-buy.aliyun.com/ecs#/custom/prepay/cn-hangzhou) 自定义购买，使用 300 元学生优惠券。配置由 AI 助手协助选择和下单，后续巡检命令为本人实际执行。

| 配置 | 选择 |
|---|---|
| 实例规格 | 经济型 e（ecs.e-c1m1.large） |
| CPU / 内存 | 2 vCPU / 2 GiB |
| 地域 | 华东 1（杭州） |
| 系统 | Ubuntu 24.04 LTS 64 位公共镜像 |
| 系统盘 | 40 GiB ESSD Entry |
| 网络 | VPC、默认交换机、独立安全组 |
| 公网带宽 | 5 Mbps 峰值，按流量计费 |
| 时长 | 1 年，不开启自动续费 |
| 登录凭证 | 创建后设置 |

<!-- more -->

### 1. 价格比较

| 一年期方案 | 实付 |
|---|---:|
| 1 Mbps 固定带宽（含学生券抵扣） | 219.59 元 |
| 3 Mbps 固定带宽（99 计划，不叠券） | 99 元 |
| 5 Mbps 峰值，按使用流量 | 0 元 |

最终选择按流量计费：

`709.73 - 424.74（活动折扣）- 284.99（学生券）= 0 元`

2026 年 12 月 31 日确认支付成功。

**注意：** 公网出流量另按 0.8 元/GB 计费，5 Mbps 是带宽上限，不是流量额度。未开通 CDT。取消默认文件备份服务，不额外购买数据盘或自动快照。

### 2. 安全组配置

新建独立安全组：

- 保留 Workbench 连接规则、IPv4 Ping。
- 不向全网开放 SSH（22）和 RDP（3389）。
- 暂不开放 HTTP（80）和 HTTPS（443），需要时再设置。

公网 IP 只是访问地址，安全组决定哪些来源和端口允许通行。后续使用 Xshell 时再配置 SSH 密钥及可信 IP。

## 二、首次登录

在 ECS 控制台选择杭州地域，找到实例并进入远程连接。

**遇到的问题：** 一开始打开了 Workbench 智能运维助手（Intelligent O&M Assistant），误将它当成 Linux 终端。

**解决方法：** 切换到真正的终端，看到 `root@<hostname>:~#` 后即可输入 Linux 命令。

另外，页面提供的 Windows 安装命令：

```powershell
irm https://workbench-cli.oss-cn-hangzhou.aliyuncs.com/install.ps1 | iex
```

这是 Workbench CLI 的安装脚本，`irm` 下载、`iex` 执行。网页版 Workbench 不需要安装 CLI，暂时不使用。

## 三、Linux 基础巡检

### 1. 登录用户与系统版本

```bash
whoami
cat /etc/os-release
```

实际输出（主要字段）：

```text
root
PRETTY_NAME="Ubuntu 24.04.5 LTS"
VERSION_ID="24.04"
VERSION_CODENAME=noble
```

当前为 root 超级管理员；系统版本与购买配置一致。后续可创建普通用户并配置 sudo。

### 2. CPU

```bash
nproc
```

```text
2
```

实际可用逻辑处理器数为 2，与实例规格一致。

### 3. 内存与 Swap

```bash
free -h
```

```text
               total        used        free      shared  buff/cache   available
Mem:           1.7Gi       387Mi       974Mi       2.5Mi       531Mi       1.3Gi
Swap:          4.0Gi          0B       4.0Gi
```

- `available`：估算新程序可使用的内存，通常比 `free` 更有参考价值。
- 系统可见内存 1.7 GiB，与标称 2 GiB 存在预留等差异。
- 已有 4 GiB Swap，未使用，无需重复配置。Swap 不等于物理内存。

**2027-01-01 内存复查**（`free -h`）：

```text
               total        used        free      shared  buff/cache   available
Mem:           1.7Gi       489Mi       279Mi       2.6Mi       1.1Gi       1.2Gi
Swap:          4.0Gi        12Ki       4.0Gi
```

`free` 只有 279 MiB，但系统估计仍有 1.2 GiB 可供新程序使用，部分缓存可以回收。判断内存是否紧张时，优先结合 `available`、Swap 使用量和实际负载。此次 Swap 仅用 12 KiB，暂未见明显内存压力；单次快照不能代替持续监控。

### 4. 磁盘

```bash
df -h
```

实际输出（根文件系统）：

```text
Filesystem      Size  Used Avail Use% Mounted on
/dev/vda3        40G  6.3G   31G  17% /
```

根文件系统容量 40G，已用 6.3G，可用 31G，使用率 17%。其他 `tmpfs` 属于内存文件系统，不是额外的磁盘。

### 5. 失败服务检查（2027-01-01）

```bash
systemctl --failed
```

实际输出：

```text
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.
```

当前没有被 systemd 标记为失败的单元。此结果不能单独证明所有应用都可用，还需要检查进程、监听端口及应用接口。

## 四、实验结果

| 检查项 | 实测 |
|---|---|
| 远程登录 | 成功，root 用户 |
| 系统 | Ubuntu 24.04.5 LTS |
| CPU | 2 vCPU |
| 内存 | 初次可用 1.3 GiB；1 月 1 日复查 1.2 GiB |
| Swap | 4 GiB，复查已用 12 KiB |
| 磁盘 | 40G，使用率 17% |
| 失败单元 | 0 |

已完成资源与失败单元检查。下一步检查系统负载、进程和端口。

## 参考资料

- [阿里云学生权益](https://university.aliyun.com/buycenter/)
- [安全组配置](https://www.alibabacloud.com/help/zh/ecs/user-guide/start-using-security-groups)
- [Workbench 远程连接](https://help.aliyun.com/zh/ecs/user-guide/connect-to-a-linux-instance-by-using-a-password-or-key)
- [Workbench CLI 安装说明](https://help.aliyun.com/zh/ecs/user-guide/install-and-configure-workbench-cli-credentials)
