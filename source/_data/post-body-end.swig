<!-- Giscus 评论系统 - 仅文章详情页显示
     依赖 GitHub Discussions，无需后端服务器
     配置指引：https://giscus.app/zh-CN -->
{% if page.layout == 'post' %}
<div class="giscus-container">
  <script src="https://giscus.app/client.js"
    data-repo="wokul4/wokul4.github.io"
    data-repo-id="R_kgDOOWsRXA"
    data-category="Announcements"
    data-category-id="DIC_kwDOOWsRXM4C8QFd"
    data-mapping="pathname"
    data-strict="0"
    data-reactions-enabled="1"
    data-emit-metadata="0"
    data-input-position="bottom"
    data-theme="preferred_color_scheme"
    data-lang="zh-CN"
    data-loading="lazy"
    crossorigin="anonymous"
    async>
  </script>
</div>
{% endif %}
