---
title: DevOps 实战笔记 Day01：阿里云 ECS 购买、登录与 Linux 巡检
date: 2026-12-31 17:08:00
updated: 2027-01-02 01:02:00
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

### 6. 进程与 CPU 排查（2027-01-01）

按内存和 CPU 分别降序查看前五个进程（包含表头共六行）：

```bash
ps aux --sort=-%mem | head -n 6
ps aux --sort=-%cpu | head -n 6
```

内存排序实测（节选）：

| 进程 | PID | %CPU | %MEM | RSS（KiB） |
|---|---:|---:|---:|---:|
| AliSecCheck | 2605 | 0.6 | 3.9 | 70652 |
| AliYunDunMonitor | 1602 | 1.5 | 2.8 | 50124 |
| tuned | 11322 | 0.0 | 1.6 | 28672 |

- `RSS` 是驻留物理内存，换算 MiB 用除以 1024，不是取余。
- `-%mem` 代表内存降序，`-%cpu` 代表 CPU 降序；不要把两列混淆。
- CPU 排序时，刚执行的 `ps` 自己出现了 100% CPU；它是短命进程，`ps` 的 CPU 百分比是进程运行以来的平均值，不能据此判定整台服务器满载。

### 7. top 实时监控

执行 `top`，按数字 `1` 分别显示两个逻辑 CPU。实际输出（节选）：

```text
up 1 day, 4:41, 1 user, load average: 0.00, 0.00, 0.00
Tasks: 114 total, 1 running, 113 sleeping, 0 stopped, 0 zombie
%Cpu0 : 1.0 us, 0.7 sy, 98.0 id, 0.0 wa, 0.3 si
%Cpu1 : 1.0 us, 0.7 sy, 98.0 id, 0.0 wa, 0.3 si
MiB Mem : 1740.9 total, 293.3 free, 471.9 used, 1149.5 buff/cache
MiB Swap: 4096.0 total, 4096.0 free, 0.0 used. 1269.0 avail Mem
```

两核空闲率约 98%，平均负载接近 0，可用内存约 1269 MiB，无僵尸进程。此时资源状态正常。

| 操作或字段 | 作用 |
|---|---|
| `100 - id` | 非空闲比例（含 I/O 等待等时间） |
| load average | 最近 1、5、15 分钟的平均负载，要结合 CPU 核数和 I/O 判断 |
| `Shift + P` | 按 CPU 排序 |
| `Shift + M` | 按内存排序 |
| `1` | 切换各逻辑 CPU 的显示 |
| `q` | 退出 |

练习时一度将 free 当成可用内存、将数字 1 当成 CPU 排序快捷键；纠正后重新做题通过。

### 8. 磁盘占用排查：约 4G 空间去了哪里

复查 `df -h`，根文件系统为 `40G  6.7G  31G  18% /`。接着检查一级目录：

```bash
du -xh --max-depth=1 / | sort -hr
```

```text
6.7G    /
2.1G    /usr
448M    /var
95M     /boot
```

现象：各子目录合计只有约 2.7G，根目录合计却为 6.7G。结合已有 Swap 容量，猜测根目录存在未单独列出的交换文件。

验证：

```bash
du -xah --max-depth=1 / | sort -hr | head -n 10
swapon --show
```

实际输出（节选）：

```text
6.7G    /
4.1G    /swapfile
2.1G    /usr
448M    /var
95M     /boot

NAME      TYPE SIZE USED PRIO
/swapfile file   4G  12K   -2
```

确认 `/swapfile` 在磁盘上占约 4.1G，即使 Swap 当前只使用 12K，交换文件的磁盘占用也不会自动消失。保留该文件，不需要清理。

排查套路：`df` 查看文件系统剩余空间，`du` 查具体占用；`-x` 不跨挂载文件系统，`--max-depth=1` 只显示一级及总计，`-a` 同时列出文件和目录，`sort -hr` 按易读容量降序。发现大目录后替换路径继续查，例如 `du -xh --max-depth=1 /var | sort -hr`。

### 9. 创建实验目录与路径切换

```bash
pwd
mkdir -p ~/devops-lab/logs
cd ~/devops-lab
pwd
cd logs
pwd
cd ..
pwd
cd -
pwd
```

实际路径依次为 `/root`、`/root/devops-lab`、`/root/devops-lab/logs`、`/root/devops-lab`、`/root/devops-lab/logs`。

- `mkdir -p`：自动创建缺少的父目录。
- `~`：当前用户家目录，此时为 `/root`；`/` 是整个目录树的根。
- `cd ..` 返回上一级，`cd -` 返回上次所在目录并打印路径。
- `cd logs` 是相对路径操作，`cd /root/devops-lab/logs` 是绝对路径操作，后续实际进入该目录成功。路径小题一度混淆 `cd /` 与 `cd ~`：前者到整个文件系统根目录，后者到当前用户家目录。

### 10. 文件操作、模拟日志与备份

在实验目录 `/root/devops-lab/logs` 创建三个空日志文件，使用 `ls -lh` 查看属性：

```bash
touch access.log error.log app.log
ls -lh
```

实际输出（节选）：

```text
-rw-r--r-- 1 root root 0 Jan  1 22:13 access.log
-rw-r--r-- 1 root root 0 Jan  1 22:13 app.log
-rw-r--r-- 1 root root 0 Jan  1 22:13 error.log
```

`-rw-r--r--` 表示普通文件，所有者可读写、组和其他用户可读，数字权限为 644。真正访问文件还需满足父目录权限。

写入模拟应用日志（不是实际运行的应用）：

```bash
echo "INFO Application started" >> app.log
echo "INFO Database connected" >> app.log
cat app.log
ls -lh
```

```text
INFO Application started
INFO Database connected
```

文件从 0 字节增长至 49 字节（含两个换行符）。`>>` 为追加写入，`>` 为覆盖写入，误用后者可能丢失原日志。

备份后继续追加一行：

```bash
cp -i app.log app.log.bak
echo "INFO Server running" >> app.log
cat app.log
cat app.log.bak
```

实际验证：原文件有三行，备份仍只有前两行，说明复制出的备份独立保存，后续修改原文件不会影响它。

恢复命令自行写出正确，随后进行实际回滚测试。

### 11. 回滚文件与版本备份（2027-01-02）

先用 `wc -l` 检查回滚前的状态，然后恢复：

```bash
wc -l app.log app.log.bak
cp -i app.log.bak app.log
wc -l app.log app.log.bak
```

实测：

```text
3 app.log
2 app.log.bak
5 total

cp: overwrite 'app.log'? y

2 app.log
2 app.log.bak
4 total
```

回滚前原文件三行，输入 `y` 确认覆盖后两份文件均为两行，行数验证通过。进一步可用 `diff -s` 验证内容完全一致，本次未见该命令的实际输出。

将备份按版本重命名并继续复制：

```bash
mv -i app.log.bak app.log.v1.bak
cp -i app.log app.log.v2.bak
mv -i error.log error_old.log
ls -lah
```

原备份名消失，v1、v2 备份与原文件均为 49 字节。`cp` 保留源文件，`mv` 则移动或重命名；在同一文件系统重命名时通常保留内容修改时间。练习查看全部文件时，最初遗漏了 `-a`，改用 `ls -lah` 后成功显示 `.` 和 `..`。

在 logs 目录内建立同级备份目录，移动两个版本：

```bash
mkdir -p ../backup
mv -i app.log.v1.bak app.log.v2.bak ../backup/
ls -lh . ../backup/
```

实测目录结构：

```text
devops-lab/
├── logs/
│   ├── access.log       0 B
│   ├── app.log         49 B
│   └── error_old.log    0 B
└── backup/
    ├── app.log.v1.bak  49 B
    └── app.log.v2.bak  49 B
```

`../backup` 指向上一级目录下的 backup，`./backup` 则指当前目录内的 backup。移动文件不改变当前工作目录。下一步独立练习跨目录查看及复制恢复文件。

### 12. 跨目录复制与内容验证

从 logs 进入同级 backup 后，使用相对路径访问 logs，无需反复切换目录：

```bash
cd ../backup
pwd
ls -lh ../logs
cp -i app.log.v2.bak ../logs/app_restore.log
ls -lh . ../logs
```

实测当前位置为 `/root/devops-lab/backup`，logs 目录新增 49 字节的 `app_restore.log`，两个备份文件均保留。

另一组复制和验证：

```bash
cp -i app.log.v1.bak ../logs/app_old.log
diff -s app.log.v1.bak ../logs/app_old.log
```

实际输出显示文件内容一致。容易写错的地方是目标目录：进入 backup 后，`./logs` 并不是同级的 logs；应该使用 `../logs`。复制并更名只需一条 `cp 源文件 目标目录/新文件名`，不用再对原备份执行 `mv`。验证时也要写完整的目标相对路径。只有 `cd` 会在这些操作中改变当前工作目录，不确定位置时先执行 `pwd`。

### 13. 安全删除测试文件和空目录

在 backup 内单独建立测试目录和文件（保留已有备份）：

```bash
mkdir rm-practice
touch rm-practice/test.log
rm -i rm-practice/test.log
```

交互验证：首次输入 `n` 后文件保留，再次输入 `y` 后删除。检查空目录：

```bash
ls -la rm-practice
rmdir rm-practice
ls -lah
```

删除前只看到 `.` 与 `..`，删除后测试目录不再存在，v1、v2 两个 49 字节备份均保留。

- `mkdir` 创建目录；`rmdir` 仅删除空目录，目录非空时拒绝。
- `rm -i` 删除前询问；不使用强制或递归删除操作清理非测试文件。

### 14. 文件管理综合笔试：配置备份与回滚

模拟情境：准备配置文件、备份、覆盖错误配置、恢复备份、使用 diff 核验、清理错误副本。独立在记事本手写命令，卷面 81/100；**本次笔试没有在服务器执行，不能记为实际配置回滚成功。**

错题整理：

| 错误写法 | 正确写法 | 原因 |
|---|---|---|
| `mkdir app.conf` | `touch app.conf` 或通过重定向创建 | mkdir 创建目录，不是文件 |
| `cp app.conf ../backup/ app.conf.v1.bak` | `cp app.conf ../backup/app.conf.v1.bak` | 路径和文件名之间不应加空格 |
| `diff -s app.conf ../backup/ app.conf.v1.bak` | `diff -s app.conf ../backup/app.conf.v1.bak` | 同样会被拆成多余参数 |
| rmdir 是创建目录 | rmdir 删除空目录 | 创建目录用 mkdir |

正确流程参考（未执行的笔试修正答案，仅限实验目录；再次练习之前先检查文件是否已存在）：

```bash
pwd
mkdir -p ~/devops-lab/config
cd ~/devops-lab/config
echo "PORT=8080
MODE=production" > app.conf
cat app.conf
cp -i app.conf ../backup/app.conf.v1.bak
echo "PORT=9999
MODE=error" > app.conf
cat app.conf ../backup/app.conf.v1.bak
mv -i app.conf app.conf.failed
cp -i ../backup/app.conf.v1.bak app.conf
diff -s app.conf ../backup/app.conf.v1.bak
rm -i app.conf.failed
ls -lah . ../backup
```

下一课：用户、用户组、权限与 sudo。

## 四、实验结果

| 检查项 | 实测 |
|---|---|
| 远程登录 | 成功，root 用户 |
| 系统 | Ubuntu 24.04.5 LTS |
| CPU | 2 vCPU |
| 内存 | 初次可用 1.3 GiB；1 月 1 日复查 1.2 GiB |
| Swap | 4 GiB，复查已用 12 KiB |
| 磁盘 | 40G，初次使用率 17%，复查 18% |
| 失败单元 | 0 |

已完成资源、失败单元、进程与实时负载检查，并完成一次磁盘占用排查。实验目录及模拟日志已建立，验证备份独立性、回滚行数及版本备份分类；跨目录复制、内容一致性检查及安全删除测试文件均已完成；文件操作笔试 81/100，配置回滚综合题尚未实际执行。接下来学习用户权限、服务管理及监听端口。

## 参考资料

- [阿里云学生权益](https://university.aliyun.com/buycenter/)
- [安全组配置](https://www.alibabacloud.com/help/zh/ecs/user-guide/start-using-security-groups)
- [Workbench 远程连接](https://help.aliyun.com/zh/ecs/user-guide/connect-to-a-linux-instance-by-using-a-password-or-key)
- [Workbench CLI 安装说明](https://help.aliyun.com/zh/ecs/user-guide/install-and-configure-workbench-cli-credentials)
