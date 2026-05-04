---
title: 写作指南
date: 2026-05-04 22:00:00
comments: false
---

本文档说明如何通过 GitHub 网页向本博客投稿。

## 前置条件

- 一个 GitHub 账号
- 仓库的写入权限（`wokul4/wokul4.github.io`）
- 用浏览器打开该仓库

## 1. 普通文章

### 1.1 切换到 source 分支

在仓库首页点击分支下拉菜单，切换到 `source` 分支。

> **不要修改 master 分支**。master 由 GitHub Actions 自动构建生成，手动修改会被覆盖。

### 1.2 创建文件

1. 进入 `source/_posts/` 目录
2. 点击右上角 **Add file** → **Create new file**
3. 文件名填写为 `文章标题.md`（建议用英文或拼音命名，如 `my-new-post.md`）

### 1.3 Front Matter

在文件内容最上方写入 Front Matter：

```yaml
---
title: 文章标题
date: 2026-05-04 20:00:00
tags:
  - 标签1
  - 标签2
categories:
  - 分类名
comments: true
---
```

然后写上正文内容。

### 1.4 提交

滚动到底部：
- 写一句提交信息，如 `Add post: 文章标题`
- 选择 **Commit directly to the source branch**
- 点击 **Commit new file**

## 2. 专题展示文章

专题展示有多个页面，需要在 GitHub 上创建多个文件。

### 2.1 主文章

在 `source/_posts/` 下创建 Markdown 文件，Front Matter 中设置：

```yaml
---
title: 专题标题
date: 2026-05-04 20:00:00
permalink: showcase/专题名/
comments: true
---
```

### 2.2 附属页面

在 `source/showcase/专题名/` 下创建目录和文件。

例如 `source/showcase/专题名/resources/index.md`：

```yaml
---
title: 资源 - 专题标题
date: 2026-05-04 20:00:00
permalink: /showcase/专题名/resources/
comments: true
---
```

> **附属页面不显示在首页**，只有主文章会出现在文章列表。

### 2.3 Tabs 导航

主文章中需要包含导航链接：

```html
<nav class="showcase-tabs">
  <a href="/showcase/专题名/" class="active">信息</a>
  <a href="/showcase/专题名/resources/">资源</a>
  <a href="/showcase/专题名/discussion/">讨论</a>
  <a href="/showcase/专题名/review/">评价</a>
</nav>
```

## 3. 图片上传与引用

### 3.1 上传图片

1. 进入 `source/images/` 目录（或子目录，如 `source/images/showcase/`）
2. 点击 **Add file** → **Upload files**
3. 选择图片上传
4. 提交到 source 分支

### 3.2 引用图片

在 Markdown 中：

```markdown
![图片说明](/images/你的图片文件名.png)
```

在 HTML 中（推荐用于专题展示）：

```html
<img src="/images/你的图片文件名.jpg" alt="图片说明" loading="lazy">
```

> 图片路径以 `/images/` 开头，表示从网站根目录开始。

## 4. Front Matter 参考

```yaml
---
title:        文章标题（必填）
date:         发布时间（可选，默认文件创建时间）
tags:         标签列表（可选）
  - 标签1
  - 标签2
categories:   分类（可选）
  - 分类名
permalink:    自定义永久链接（可选）
comments:     true 或 false（可选，默认 true）
---
```

## 5. 提交后

提交到 `source` 分支后，GitHub Actions 会自动：

1. 检出 `source` 分支
2. 安装依赖
3. 执行 `hexo generate` 生成静态文件
4. 将生成的 `public/` 目录推送到 `master` 分支
5. GitHub Pages 自动更新

整个流程通常需要 1-2 分钟。

## 6. 查看部署状态

1. 打开仓库 **Actions** 标签页
2. 可以看到名为 `Deploy Hexo to GitHub Pages` 的工作流
3. 点击最新的一次运行查看详情
4. 绿色勾表示部署成功，红色叉表示失败

## 7. 注意事项

- **不要修改 master 分支**，所有文件都提交到 source
- **不要执行 `git push --force`**
- 文件名建议使用英文或拼音，避免 URL 编码问题
- 图片太大可能影响页面加载速度，建议先压缩
- 如果文章未显示，请检查 Front Matter 格式（特别是冒号后面的空格）
- 如果部署失败，去 Actions 页面查看具体错误信息
