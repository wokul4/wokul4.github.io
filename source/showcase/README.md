---
layout: false
---

# Showcase 专题展示模板使用说明

## 概述

Showcase 专题展示用于制作内容丰富的专题页面。结构如下：

```
source/
├── _posts/
│   └── YOUR_SLUG.md           ← 主文章（会显示在首页列表）
└── showcase/
    └── YOUR_SLUG/
        ├── resources/          ← 附属页面（不在首页显示）
        │   └── index.md
        ├── discussion/
        │   └── index.md
        └── review/
            └── index.md
```

## 如何创建新的 Showcase 专题

### 第 1 步：确定专题 slug

专题 slug 是 URL 中的路径标识，建议用英文小写，例如 `genshin-impact`、`cyberpunk-2077`。

以下用 `YOUR_SLUG` 代指。

### 第 2 步：创建主文章

复制 `source/_posts/【模板】专题展示文章.md` 为 `source/_posts/YOUR_SLUG.md`。

修改 Front Matter：

```yaml
---
title: YOUR_TITLE                    # 专题标题
date: 2025-01-01 00:00:00           # 发表日期
tags:
  - 标签1
  - 标签2
categories:
  - 分类名
permalink: showcase/YOUR_SLUG/      # ← 固定路径格式
comments: true                      # 开启评论区
---
```

### 主文章为什么要放在 `source/_posts/`？

因为 Hexo 只扫描 `source/_posts/` 下的 Markdown 文件生成文章列表。主文章放在这里才能出现在首页、归档页、RSS 中。通过 `permalink` 把 URL 固定到 `/showcase/YOUR_SLUG/`，不影响路径美观。

### 第 3 步：创建附属页面

在 `source/showcase/YOUR_SLUG/` 下创建子页面目录，每个目录中放 `index.md`。

示例 —— `source/showcase/YOUR_SLUG/resources/index.md`：

```yaml
---
title: 资源 - YOUR_TITLE
date: 2025-01-01 00:00:00
permalink: /showcase/YOUR_SLUG/resources/
comments: true                      # 子页面也要启用评论
---
```

> **附属页面不显示在首页**，因为它们不在 `source/_posts/` 下。访问者只能通过主文章的 Tabs 导航进入。

### 第 4 步：修改 Tabs 链接

主文章中的 Tabs 导航需要指向正确路径：

```html
<nav class="showcase-tabs">
  <a href="/showcase/YOUR_SLUG/" class="active">信息</a>
  <a href="/showcase/YOUR_SLUG/resources/">资源</a>
  <a href="/showcase/YOUR_SLUG/discussion/">讨论</a>
  <a href="/showcase/YOUR_SLUG/review/">评价</a>
</nav>
```

- Tabs 是页面跳转（`<a href="...">`），不是页面内锚点，不使用 `#` 或 `scrollIntoView`。
- 当前页面对应的 Tab 加 `class="active"`。

### 第 5 步：图片

专题图片统一放在 `source/images/showcase/` 目录下。

在 Markdown 中引用：

```html
<img src="/images/showcase/YOUR_SLUG-1.jpg" alt="说明文字" loading="lazy">
```

建议使用 `<img>` 标签而非 Markdown 图片语法，因为可以加 `loading="lazy"` 和样式 class。

### 第 6 步：评论

- 主文章和附属页面的 Front Matter 都需要设置 `comments: true`。
- Giscus 评论系统已全局配置，根据 `page.comments` 条件显示。
- 无需额外操作。

### 第 7 步：测试

```bash
npx hexo clean
npx hexo generate
npx hexo server
```

访问：

- `/showcase/YOUR_SLUG/` — 主文章正常
- `/showcase/YOUR_SLUG/resources/` — 子页面正常
- Tabs 点击后正常跳转
- 评论区正常显示
- 首页和归档中能看到该文章

### 第 8 步：部署

```bash
git add .
git commit -m "Add showcase: YOUR_SLUG"
git push origin source
```

GitHub Actions 会自动构建并部署到 master 分支。

---

## 通用模板

以下是一个可直接复制使用的模板：

### 主文章 `source/_posts/YOUR_SLUG.md`

```yaml
---
title: YOUR_TITLE
date: 2025-01-01 00:00:00
tags:
  - 标签1
  - 标签2
categories:
  - 分类名
permalink: showcase/YOUR_SLUG/
comments: true
---

<div class="showcase-post-layout">

<nav class="showcase-tabs">
  <a href="/showcase/YOUR_SLUG/" class="active">信息</a>
  <a href="/showcase/YOUR_SLUG/resources/">资源</a>
  <a href="/showcase/YOUR_SLUG/discussion/">讨论</a>
  <a href="/showcase/YOUR_SLUG/review/">评价</a>
</nav>

<section class="showcase-card">

<p class="showcase-quote">"核心文案"</p>

介绍文字段落。

<hr class="showcase-divider">

<div class="showcase-image-grid">
  <img src="/images/showcase/YOUR_SLUG-1.jpg" alt="图1" loading="lazy">
  <img src="/images/showcase/YOUR_SLUG-2.jpg" alt="图2" loading="lazy">
  <img src="/images/showcase/YOUR_SLUG-3.jpg" alt="图3" loading="lazy">
</div>

</section>

</div>
```

### 附属页面 `source/showcase/YOUR_SLUG/resources/index.md`

```yaml
---
title: 资源 - YOUR_TITLE
date: 2025-01-01 00:00:00
permalink: /showcase/YOUR_SLUG/resources/
comments: true
---

资源内容。
```

### 附属页面 `source/showcase/YOUR_SLUG/discussion/index.md`

```yaml
---
title: 讨论 - YOUR_TITLE
date: 2025-01-01 00:00:00
permalink: /showcase/YOUR_SLUG/discussion/
comments: true
---

讨论内容。
```

### 附属页面 `source/showcase/YOUR_SLUG/review/index.md`

```yaml
---
title: 评价 - YOUR_TITLE
date: 2025-01-01 00:00:00
permalink: /showcase/YOUR_SLUG/review/
comments: true
---

评价内容。
```
