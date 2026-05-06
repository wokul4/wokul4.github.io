![banner](images/readme/banner.png)

# wokul 的小站

个人博客，记录技术探索与日常随想。基于 Hexo + NexT 构建，部署在 GitHub Pages。

## 技术栈

- **框架**: [Hexo](https://hexo.io/) 7.3.0
- **主题**: [NexT](https://theme-next.js.org/) 7.8.0 (Muse 风格)
- **部署**: GitHub Pages + GitHub Actions 自动构建
- **评论**: [Giscus](https://giscus.app/)（基于 GitHub Discussions）
- **搜索**: hexo-generator-searchdb（本地搜索）
- **RSS**: hexo-generator-feed
- **音乐**: APlayer + 网易云歌单

## 分支策略

| 分支 | 内容 | 说明 |
|------|------|------|
| `source` | Hexo 源码（文章、配置、主题配置） | 日常开发分支 |
| `master` | 静态页面（`hexo generate` 产物） | 由 GitHub Actions 自动推送，**不要手动修改** |

本地使用 `master` 分支追踪远程 `source` 分支，`hexo d` 或 Actions 自动部署到 `master`。

## 目录结构

```
├── _config.yml               # Hexo 主配置
├── images/                    # README 用图
├── source/
│   ├── _posts/                # 文章（Markdown）
│   ├── _data/                 # 自定义注入
│   │   ├── next.yml           # NexT 配置覆盖
│   │   ├── styles.styl        # 自定义样式
│   │   ├── head.swig          # head 注入
│   │   └── body-end.swig      # body 注入
│   ├── images/                # 博客图片资源
│   │   └── backgrounds/       # 背景图片
│   ├── showcase/              # Showcase 专题页面
│   ├── robots.txt
│   ├── 404.md
│   └── manifest.json          # PWA manifest
├── scripts/                   # Hexo 自定义脚本
├── themes/next/               # NexT 主题（不直接修改）
└── .github/workflows/         # GitHub Actions 部署配置
```

## 本地开发

```bash
# 安装依赖
npm install

# 启动本地预览（默认 http://localhost:4000）
hexo clean && hexo g && hexo s

# 新建文章
hexo new "文章标题"

# 生成静态文件
hexo generate
```

## 部署

### 自动部署（推荐）

推送 `source` 分支到 GitHub，Actions 会自动构建并部署到 `master`：

```bash
git push origin master:source
```

### 手动部署

```bash
hexo clean && hexo g && hexo d
```

## 文章分类

- **日记** — 日常记录
- **技术文档** — Docker、服务器、虚拟机等技术教程
- **随笔** — 杂谈、专题

## 功能特性

- 本地搜索
- RSS 订阅（Atom）
- Giscus 评论系统
- APlayer 音乐播放器（网易云歌单）
- PWA 支持（可安装、离线缓存）
- Sitemap 与 SEO
- 代码块一键复制
- 图片点击放大 / 懒加载
- 阅读进度条
- 文章目录 TOC
- 访问统计
- Showcase 专题模板
- 背景切换器
- 顶部导航「更多」下拉菜单
- 首页文章卡片统一高度

## 自定义注入

所有自定义通过 `source/_data/` 注入实现，不动主题源码：

| 文件 | 作用 |
|------|------|
| `next.yml` | NexT 主题配置覆盖 |
| `styles.styl` | 全站自定义样式 |
| `head.swig` | `<head>` 注入 |
| `body-end.swig` | `</body>` 前注入 |

## 协议

- 博客文章采用 [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/)
- 代码采用 MIT License
