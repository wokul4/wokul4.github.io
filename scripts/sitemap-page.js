/**
 * 生成人类可读的站点地图页面 /sitemap/
 * 不影响 hexo-generator-sitemap 生成的 /sitemap.xml（搜索引擎用）
 */
hexo.extend.generator.register('sitemap-page', function(locals) {
  const posts = locals.posts.sort('-date').toArray();

  // 按年份分组
  const groups = {};
  posts.forEach(function(p) {
    const year = p.date.year();
    if (!groups[year]) groups[year] = [];
    groups[year].push(p);
  });
  const years = Object.keys(groups).sort().reverse();

  // 生成 HTML
  let html = '<div class="sitemap-page">';
  html += '<p>共 ' + posts.length + ' 篇文章</p>';

  years.forEach(function(year) {
    html += '<h2>' + year + '</h2>';
    html += '<ul class="sitemap-post-list">';
    groups[year].forEach(function(p) {
      const date = p.date.format('YYYY-MM-DD');
      const cats = (p.categories && p.categories.length)
        ? p.categories.map(function(c) { return '<a href="' + c.path + '">' + c.name + '</a>'; }).join(', ')
        : '';
      const tags = (p.tags && p.tags.length)
        ? p.tags.map(function(t) { return '<a href="' + t.path + '">' + t.name + '</a>'; }).join(', ')
        : '';

      html += '<li>';
      html += '<span class="sitemap-post-date">' + date + '</span>';
      html += ' <a href="' + p.path + '" class="sitemap-post-title">' + p.title + '</a>';
      if (cats) html += '<br><span class="sitemap-post-meta">分类: ' + cats + '</span>';
      if (tags) html += '<br><span class="sitemap-post-meta">标签: ' + tags + '</span>';
      html += '</li>';
    });
    html += '</ul>';
  });

  html += '</div>';

  return {
    path: 'sitemap/index.html',
    data: {
      title: '站点地图',
      content: html
    },
    layout: ['page']
  };
});
