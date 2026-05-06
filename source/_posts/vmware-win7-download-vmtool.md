---
title: VMware 的 Win7 系统如何下载 VMTool
date: 2026-05-06 13:20:00
updated: 2026-05-06 13:20:00
categories:
  - 虚拟机
tags:
  - VMware
  - Windows 7
  - VMware Tools
  - VMTools
  - Win7
description: 记录 VMware Win7 系统下载并安装 VMware Tools 的完整流程，包括 Win7 必备补丁、ISO 挂载、安装顺序、共享文件夹验证以及 VSock/VMCI 驱动报错处理。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/流星世界演绎者梅露.jpg') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"Windows 7 已停止支持，但 VMware Tools 的安装依然有章可循。"</p>

VMware Win7 虚拟机安装 VMware Tools 时经常遇到共享文件夹不显示、驱动签名验证失败或安装后黑屏等问题。本文记录从 Win7 补丁安装到 VMware Tools 下载、安装、验证的完整流程。

</section>

</div>

## 前言

在 VMware 中安装 Windows 7 后，很多用户会遇到一个典型问题：**VMware Tools 安装失败、共享文件夹不显示，或者安装过程中提示 VSock / VMCI 驱动无法自动安装**。

本文中的 **vmtool** 指的是 **VMware Tools**。它是 VMware 为虚拟机提供的一组增强组件，安装后可以改善鼠标、显示、剪贴板、拖拽、共享文件夹和虚拟机驱动兼容性。

Win7 系统较旧，直接安装新版 VMware Tools 时可能因为系统缺少 SHA-2 签名支持而失败。因此，推荐先安装 Win7 前置补丁，再安装 VMware Tools。

## 资源下载

本文使用的 Win7 前置补丁资源如下：

```text
迅雷链接分享文件：update.zip
链接：https://pan.xunlei.com/s/VOrvmDBxKz7_5NQy1_KFPipXA1?pwd=6fcz#
复制这段内容后打开迅雷，查看更方便
```

`update.zip` 主要用于准备 Windows 7 安装 VMware Tools 前需要的补丁文件，通常包含：

```text
KB4490628
KB4474419
```

其中：

| 补丁 | 作用 |
|---|---|
| KB4490628 | Windows 7 服务堆栈更新，用于提高后续更新安装兼容性 |
| KB4474419 | Windows 7 SHA-2 代码签名支持更新，用于解决新版驱动签名验证问题 |

> 建议优先使用 Windows 7 SP1 原版系统。精简版、Ghost 版或缺少系统组件的 Win7，可能仍然出现补丁不适用或驱动安装失败的问题。

## 适用环境

| 项目 | 说明 |
|---|---|
| 虚拟化软件 | VMware Workstation / VMware Player |
| 虚拟机系统 | Windows 7 SP1 |
| 系统位数 | 32 位或 64 位，需下载对应补丁 |
| 工具组件 | VMware Tools / VMTools |
| 常见用途 | 修复共享文件夹不显示、驱动安装失败、VSock / VMCI 报错 |

## 常见问题现象

Win7 虚拟机未正确安装 VMware Tools 时，通常会出现以下现象：

1. VMware 中已经开启共享文件夹，但 Win7 系统里看不到。
2. 在 Win7 中访问 `\\vmware-host\Shared Folders` 失败。
3. 安装 VMware Tools 时提示 VSock 驱动无法自动安装。
4. VMCI、VMHGFS、共享文件夹组件安装失败。
5. 安装 VMware Tools 后重启黑屏。
6. 鼠标、分辨率、剪贴板、拖拽等增强功能不正常。

其中比较典型的报错如下：

```text
安装程序无法自动安装 Virtual Machine Communication Interface Sockets (VSock) 驱动程序。
必须手动安装此驱动程序。
```

## 原因说明

Windows 7 默认环境较旧，新版 VMware Tools 中的部分驱动使用较新的代码签名方式。如果系统缺少 SHA-2 相关支持，Win7 可能无法验证这些驱动签名，导致安装失败。

容易受影响的组件包括：

- VMCI
- VSock
- VMware Shared Folders
- VMHGFS
- VMware SVGA 显示驱动

所以在 Win7 中安装 VMware Tools 前，建议先安装：

```text
KB4490628
KB4474419
```

## 第一步：确认 Win7 系统位数

在 Win7 虚拟机中打开：

```text
计算机 → 右键 → 属性
```

查看系统类型：

| Win7 系统类型 | 需要使用的补丁版本 |
|---|---|
| 32 位系统 | x86-based Systems |
| 64 位系统 | x64-based Systems |

注意不要下载或使用以下版本：

- Windows Server 2008 R2
- Windows Embedded
- Itanium
- ARM
- 其他非 Windows 7 对应版本

如果系统位数不匹配，安装补丁时通常会提示：

```text
此更新不适用于你的计算机
```

## 第二步：准备 update.zip 补丁包

下载并解压上方提供的 `update.zip` 后，可以看到 Win7 补丁文件或已经打包好的补丁 ISO。

示例中，宿主机上已经准备好 `update` 文件夹和 Windows 7 x64 补丁 ISO，并在 VMware 的 CD/DVD 设置中选择了"使用 ISO 映像文件"。

![在宿主机中准备 update 文件夹和 Win7 补丁 ISO，并在 VMware CD/DVD 设置中挂载 ISO](/images/vmware-win7-download-vmtool/01-mount-update-iso.png)

建议将两个 `.msu` 补丁文件放在同一个目录或 ISO 中，便于在 Win7 虚拟机里一次性复制。

常见文件名类似：

```text
windows6.1-kb4490628-x64.msu
windows6.1-kb4474419-v3-x64.msu
```

实际文件名可能带有更长的校验字符串，只要确认补丁编号和系统位数正确即可。

## 第三步：将补丁传入 Win7 虚拟机

由于 VMware Tools 尚未安装成功，共享文件夹此时通常不可用。因此推荐使用 ISO 方式传输补丁。

操作路径如下：

```text
关闭 Win7 虚拟机
→ 打开虚拟机设置
→ 选择 CD/DVD
→ 勾选"已连接"或"启动时连接"
→ 选择"使用 ISO 映像文件"
→ 浏览并选择补丁 ISO
→ 启动 Win7
```

进入 Win7 后，打开：

```text
计算机 → DVD 驱动器
```

可以看到 `KB4474419` 和 `KB4490628` 两个补丁文件。

![Win7 DVD 驱动器中显示 KB4474419 与 KB4490628 两个补丁文件](/images/vmware-win7-download-vmtool/02-win7-dvd-update-files.png)

建议先把这两个补丁复制到桌面或 `D:\update` 这类本地目录，再执行安装。不要直接在 ISO 里安装，避免读取中断或路径异常。

## 第四步：安装 Win7 必备补丁

安装顺序建议如下：

```text
1. 先安装 KB4490628
2. 重启 Win7
3. 再安装 KB4474419
4. 再次重启 Win7
```

### 1. 安装 KB4490628

双击 `KB4490628` 对应的 `.msu` 文件，按提示安装。

安装完成后，必须重启 Win7。

### 2. 安装 KB4474419

重启进入系统后，再安装 `KB4474419` 对应的 `.msu` 文件。

安装完成后，再次重启 Win7。

### 3. 补丁安装提示处理

如果提示：

```text
此更新已安装
```

说明系统中已有该补丁，可以跳过。

如果提示：

```text
此更新不适用于你的计算机
```

优先检查以下内容：

| 检查项 | 说明 |
|---|---|
| 系统是否为 Win7 SP1 | 非 SP1 版本可能无法安装 |
| 补丁位数是否匹配 | 32 位用 x86，64 位用 x64 |
| 是否误用 Server 版本 | 不要使用 Windows Server 2008 R2 补丁 |
| 系统是否为精简版 | 精简版可能缺少 Windows Update Standalone Installer 组件 |

## 第五步：下载或挂载 VMware Tools

Win7 补丁安装完成后，再处理 VMware Tools。

在 VMware Workstation 中，通常可以通过菜单挂载 VMware Tools：

```text
虚拟机 → 安装 VMware Tools
```

如果菜单方式无法使用，也可以手动挂载 VMware Tools ISO，例如：

```text
VMware-tools-windows-12.4.5-23787635.iso
```

注意不要下载成或挂载成：

```text
VMware-tools-windows-12.4.5-23787635.iso.sha
```

`.iso.sha` 是校验文件，不是安装镜像，不能用于安装 VMware Tools。

| 文件类型 | 是否可用于安装 | 说明 |
|---|---|---:|---|
| `.iso` | 是 | VMware Tools 安装镜像 |
| `.iso.sha` | 否 | 校验文件，不能挂载安装 |

## 第六步：安装 VMware Tools

挂载 VMware Tools ISO 后，在 Win7 中打开：

```text
计算机 → DVD 驱动器
```

找到：

```text
setup.exe
```

右键选择：

```text
以管理员身份运行
```

### 推荐安装方式

如果系统没有黑屏历史，选择：

```text
典型安装 / Typical
```

安装完成后重启 Win7。

### 有黑屏风险时的安装方式

如果之前安装 VMware Tools 后出现过黑屏，建议选择：

```text
自定义安装 / Custom
```

暂时不要安装显示驱动相关组件，例如：

```text
SVGA Driver
Display Driver
VMware SVGA
```

保留共享文件夹相关组件，例如：

```text
Shared Folders
VMware Host-Guest Filesystem
VMHGFS
```

这样可以先恢复共享文件夹功能，避免显卡驱动导致系统再次黑屏。

## 第七步：验证 VMware Tools 是否生效

安装完成并重启后，可以通过以下方式验证。

### 1. 验证共享文件夹

按下：

```text
Win + R
```

输入：

```text
\\vmware-host\Shared Folders
```

如果可以打开，说明 VMware Shared Folders 已经生效。

也可以直接访问具体共享目录：

```text
\\vmware-host\Shared Folders\共享文件夹名称
```

### 2. 验证鼠标和分辨率

如果 VMware Tools 安装正常，通常会看到：

- 鼠标在宿主机和虚拟机之间切换更顺畅。
- Win7 分辨率可以自动适配窗口大小。
- 剪贴板复制粘贴功能可用。
- 共享文件夹可以访问。

## 可选：将共享文件夹映射为盘符

如果希望共享文件夹像磁盘一样显示，可以映射为网络驱动器。

操作步骤：

```text
计算机
→ 映射网络驱动器
→ 选择盘符，例如 Z:
→ 文件夹填写：\\vmware-host\Shared Folders\共享文件夹名称
→ 完成
```

映射后，可以在"计算机"中直接看到对应盘符。

## 黑屏故障处理

如果安装补丁或 VMware Tools 后重启出现黑屏，优先按以下顺序处理。

### 1. 关闭 3D 加速

关闭 Win7 虚拟机，在 VMware 中进入：

```text
虚拟机设置 → 显示器
```

取消勾选：

```text
加速 3D 图形
```

然后重新启动 Win7。

### 2. 进入安全模式卸载显示驱动

启动 Win7 时连续按：

```text
F8
```

选择：

```text
安全模式
```

进入系统后打开设备管理器：

```text
Win + R → devmgmt.msc
```

找到：

```text
显示适配器
```

如果存在：

```text
VMware SVGA 3D
```

右键卸载。

如果出现：

```text
删除此设备的驱动程序软件
```

建议勾选，然后重启系统。

### 3. 使用最后一次正确配置

如果安全模式无法进入，可以在 F8 菜单中选择：

```text
最后一次正确的配置
```

### 4. 使用系统还原

如果仍然无法进入系统，可以使用 Win7 安装 ISO 启动，进入修复环境后选择：

```text
修复计算机 → 系统还原
```

将系统还原到安装补丁或 VMware Tools 之前的还原点。

## VSock / VMCI 驱动失败处理

如果安装 VMware Tools 时仍提示 VSock 或 VMCI 驱动安装失败，按以下顺序排查：

| 排查项 | 处理方式 |
|---|---|
| Win7 不是 SP1 | 更换或升级为 Windows 7 SP1 |
| 未安装 KB4490628 | 先安装 KB4490628 并重启 |
| 未安装 KB4474419 | 再安装 KB4474419 并重启 |
| 挂载的是 `.iso.sha` | 重新挂载真正的 `.iso` 文件 |
| 使用精简版系统 | 建议改用原版 Win7 SP1 镜像 |
| 未使用管理员权限 | 右键 `setup.exe`，选择"以管理员身份运行" |
| 安装后黑屏 | 关闭 3D 加速，必要时自定义安装并跳过 SVGA 显示驱动 |

## 推荐完整流程

建议按以下顺序操作：

```text
1. 安装 Windows 7 SP1
2. 确认 Win7 是 32 位还是 64 位
3. 下载并解压 update.zip
4. 准备 KB4490628 和 KB4474419
5. 将补丁制作成 ISO 或使用现成 ISO
6. 在 VMware 中挂载补丁 ISO
7. 在 Win7 中打开 DVD 驱动器
8. 将两个补丁复制到 Win7 本地目录
9. 安装 KB4490628
10. 重启 Win7
11. 安装 KB4474419
12. 再次重启 Win7
13. 挂载 VMware Tools ISO
14. 以管理员身份运行 setup.exe
15. 选择典型安装或自定义安装
16. 安装完成后重启 Win7
17. 访问 \\vmware-host\Shared Folders 验证共享文件夹
18. 如有需要，映射为网络驱动器
```

## 常见错误对照表

| 错误现象 | 可能原因 | 处理方式 |
|---|---|---|
| 共享文件夹不显示 | VMware Tools 未安装或未生效 | 安装 VMware Tools 后重启 |
| 下载到了 `.iso.sha` | 下载了校验文件 | 重新下载或重新挂载 `.iso` 文件 |
| VSock 驱动安装失败 | Win7 缺少 SHA-2 支持 | 安装 KB4490628 和 KB4474419 |
| VMCI 驱动安装失败 | 驱动签名验证失败 | 安装补丁后重装 VMware Tools |
| 安装后黑屏 | VMware SVGA 显示驱动异常 | 关闭 3D 加速，安全模式卸载显示驱动 |
| 补丁不适用 | 位数或系统版本不匹配 | 下载正确的 x86 / x64 Win7 SP1 补丁 |
| DVD 驱动器不显示 ISO | CD/DVD 未连接 | 勾选"已连接"和"启动时连接" |
| `\\vmware-host\Shared Folders` 打不开 | Shared Folders 组件未安装 | 重新安装 VMware Tools，保留 VMHGFS 组件 |

## 总结

VMware 的 Win7 系统下载和安装 vmtool 时，不建议直接安装 VMware Tools。更稳定的做法是：

```text
先安装 KB4490628
再安装 KB4474419
最后安装 VMware Tools
```

如果目标只是恢复共享文件夹，可以在自定义安装 VMware Tools 时优先保留 `Shared Folders / VMHGFS` 组件；如果系统有黑屏历史，可以暂时跳过 SVGA 显示驱动，等系统稳定后再单独处理显示驱动。
