---
title: ScreenRecorder 录屏助手 - 自研 Windows 桌面录屏工具
date: 2026-05-07 20:00:00
updated: 2026-05-07 20:00:00
categories:
  - 软件
tags:
  - 录屏
  - ScreenRecorder
  - 屏幕录制
  - C++
  - FFmpeg
  - DirectX
  - WASAPI
  - 桌面工具
description: 介绍自研的 Windows 桌面录屏工具 ScreenRecorder，支持显示器/窗口录制、系统声音、麦克风混音，基于 DDA + FFmpeg 实现，深色中文界面，热键操控，MKV 输出。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/星之终途 (4).jpg') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"轻量、原生、不打扰 — 一款为 Windows 桌面录制而生的工具。"</p>

ScreenRecorder 是一款自研的 Windows 桌面录屏工具，基于 Direct3D 11 + Desktop Duplication API 捕获画面，FFmpeg 编码 H.264/AAC 并封装为 MKV。支持显示器/窗口录制、系统声音、麦克风混音，全局热键操控，深色中文界面。当前版本 0.1.0-beta。

</section>

</div>

## 前言

市面上录屏工具不少，但要么太重（OBS 配置繁琐），要么捆绑广告，要么编码管线老旧。ScreenRecorder 的目标是**覆盖常见桌面录制场景**：教程录制、会议记录、Bug 复现、游戏片段 — 不需要 OBS 那样复杂的场景编排，但比系统自带录屏更灵活。

核心思路：**DDA 抓帧 → FFmpeg 编码 → MKV 封装**，全程原生 C++，不依赖 Electron、不用 Python 桥接。

## 应用界面

![ScreenRecorder 主界面](/images/screenrecorder/screenshot.png)

## 下载

当前版本：**0.1.0-beta**

```text
迅雷链接分享文件：ScreenRecorderSetup_0.1.0-beta.exe
链接：https://pan.xunlei.com/s/VOryHNLfXhazHHN3WSuNvoJ9A1?pwd=sa4s#
复制这段内容后打开迅雷，查看更方便
```

下载后双击安装包，选择安装目录即可。安装完成后桌面和开始菜单均有快捷方式。

## 功能特性

| 功能 | 说明 |
|------|------|
| 显示器录制 | 选择任意显示器全屏录制，默认主屏幕 |
| 窗口录制 | 通过 DDA 区域裁剪录制指定窗口 |
| 系统声音 | WASAPI 回环捕获系统音频输出 |
| 麦克风 | WASAPI 捕获麦克风输入，自动与系统音混音 |
| 帧率可选 | 30 / 60 FPS，固定帧间隔输出 |
| 自定义码率 | 2500 / 5000 / 10000 kbps 或手动输入 |
| MKV 输出 | `captures/ScreenRecorder_YYYYMMDD_HHMMSS.mkv` |
| 热键控制 | Ctrl+Alt+R 开始/停止，Ctrl+Alt+P 暂停/继续 |
| 深色中文 UI | 原生 Win32 + GDI+ 双缓冲绘制，无闪烁 |

## 技术栈

| 层级 | 技术 |
|------|------|
| 语言 | C++20 |
| 构建 | CMake 3.20+ / MSVC 2022 |
| 视频捕获 | Direct3D 11 + Desktop Duplication API (DXGI) |
| 视频编码 | FFmpeg libx264 → H.264 (YUV420P) |
| 音频捕获 | WASAPI 回环录制 + 麦克风采集 |
| 音频混音 | 自研双通道浮点混音器 |
| 音频编码 | FFmpeg AAC (FLTP) |
| 封装 | Matroska (MKV) |
| A/V 同步 | 固定帧率输出 + 音频 PTS 时钟限流 + Stop 尾部补齐 |
| UI 框架 | 原生 Win32 API + GDI+ 双缓冲绘制 |
| 安装包 | Inno Setup 6 |

## 核心管线

### 视频管线

```text
DDA AcquireFrame → ID3D11Texture2D (BGRA)
  → CopySubresourceRegion → staging texture
  → Map → RGBA buffer
  → libswscale (BGRA→YUV420P) → AVFrame
  → libx264 → AVPacket
  → av_interleaved_write_frame → MKV
```

### 音频管线

```text
WASAPI Capture (loopback + mic)
  → float sample buffers
  → AudioMixer (双通道浮点累加 + soft clip)
  → AAC encoder (FFmpeg, FLTP)
  → AVPacket
  → PTS rescale → av_interleaded_write_frame → MKV
```

### A/V 同步

- 录制线程以固定帧率运行（1000/fps ms 间隔）
- DDA 超时时自动重复上一帧，保证帧率稳定
- 音频基于录制运行时钟限流，防止无限积压
- 停止时 `av_write_trailer` 前补齐尾部音频帧
- 最终 A/V delta < 0.5 秒

## 使用方法

1. 启动后自动选择主屏幕作为录制源
2. 在「录制源」下拉框可切换显示器或窗口
3. 设置帧率（30 / 60 FPS）、码率、音频选项
4. 输出路径自动生成，也可点击「浏览」自定义
5. 点击**开始录制**或按 `Ctrl+Alt+R`
6. 录制中状态栏实时显示时长和文件大小
7. 点击**停止录制**或再次按 `Ctrl+Alt+R`
8. 录制完成后弹出提示，可打开文件所在目录

## 键盘快捷键

| 快捷键 | 功能 |
|--------|------|
| Ctrl+Alt+R | 开始 / 停止录制 |
| Ctrl+Alt+P | 暂停 / 继续录制 |

## 系统要求

- Windows 10 x64 或 Windows 11 x64
- 无需额外安装 FFmpeg（DLL 已内置）

## 已知限制

- 窗口录制使用 DDA + 区域裁剪，非真正逐窗口捕获
- 窗口被遮挡时可能录到遮挡画面
- 独占全屏游戏可能导致 ACCESS_LOST
- 反作弊游戏很可能拒绝 DDA 捕获
- HDR 色彩未做转换处理
- **本工具不是 OBS 替代品**，覆盖常见桌面录制场景即可

## 项目结构

```text
luping/
├── app/              # UI 层：主窗口、控件、热键
├── core/             # 核心调度：录制控制器、配置
├── capture/          # 视频捕获：DDA、显示器/窗口枚举
├── encoder/          # 视频编码：FFmpeg H.264 + MKV 封装
├── audio/            # 音频：WASAPI 捕获、混音、AAC 编码
├── platform/         # 平台层：D3D11 设备、日志
├── ui/               # UI 辅助：背景渲染
├── installer/        # Inno Setup 安装脚本
├── scripts/          # 构建/打包/图标生成脚本
├── resources/        # 图标资源
├── assets/           # UI 素材
└── dist/             # 发布产物
```

## 总结

ScreenRecorder 的核心定位是**轻量、原生、不打扰**。如果你需要一个能快速开始录制、不占资源、无广告的 Windows 录屏工具，可以试试看。当前是 beta 版本，有问题欢迎反馈。

> Beta 版本不保证所有环境稳定。关键任务或生产环境使用请自行承担风险。游戏录制兼容性不做保证。
