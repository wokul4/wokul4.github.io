<script src="https://cdn.jsdelivr.net/npm/aplayer/dist/APlayer.min.js"></script>
<div id="aplayer-container"></div>
<script>
(function() {
  function init(localData) {
    if (typeof APlayer === 'undefined') {
      return setTimeout(function() { init(localData); }, 500);
    }
    try {
      new APlayer({
        container: document.getElementById('aplayer-container'),
        fixed: true,
        mini: true,
        autoplay: false,
        loop: 'all',
        order: 'list',
        preload: 'auto',
        volume: 0.7,
        mutex: true,
        listFolded: true,
        theme: '#b7daff',
        audio: localData || []
      });
      moveToRight();
    } catch(e) {
      console.error('APlayer:', e);
    }
  }

  function moveToRight() {
    // 等待 APlayer 渲染完成，将播放器定位到右下角
    var t = setInterval(function() {
      var el = document.querySelector('.aplayer-fixed');
      if (el) {
        el.style.setProperty('left', 'auto', 'important');
        el.style.setProperty('right', '0', 'important');
      }
      var body = document.querySelector('.aplayer-fixed .aplayer-body');
      if (body) {
        body.style.setProperty('left', 'auto', 'important');
        body.style.setProperty('right', '0', 'important');
      }
    }, 100);
    setTimeout(function() { clearInterval(t); }, 5000);
  }

  // ---- 数据加载 ----
  fetch('/music/playlist.json')
    .then(function(r) { return r.json(); })
    .then(function(data) {
      if (data && data.length > 0) { init(data); }
      else { throw new Error('empty'); }
    })
    .catch(function() {
      var url = 'https://api.injahow.cn/meting/?server=netease&type=playlist&id=4892707946';
      fetch(url)
        .then(function(r) { return r.json(); })
        .then(function(d) {
          if (d && d.length > 0) {
            init(d.map(function(s) {
              var id = s.url.split('id=').pop();
              return { name: s.name, artist: s.artist, url: 'https://api.injahow.cn/meting/?server=netease&type=url&id=' + id + '&br=999000', cover: s.pic, lrc: s.lrc };
            }));
          }
        })
        .catch(function() {
          init([{ name: 'Flamo', artist: 'Sample', url: '/music/Flamo.mp3', cover: '/images/星之终途 (6).jpg' }]);
        });
    });
})();
</script>

<!-- Giscus 评论系统 -->
{% if page.layout == 'post' or page.comments %}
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

<!-- 横幅右上角 "更多" 下拉菜单 -->
<script>
document.addEventListener('DOMContentLoaded', function() {
  if (document.getElementById('nav-more-ready')) return;

  var menu = document.getElementById('menu');
  if (!menu) return;

  // ----- 收集所有菜单项供移动端使用 -----
  var allMenuItems = menu.querySelectorAll('.menu-item');
  var mobileLinks = [];
  allMenuItems.forEach(function(li) {
    var a = li.querySelector('a');
    if (!a) return;
    var href = a.getAttribute('href');
    var text = a.textContent.trim();
    if (!text) return;
    mobileLinks.push({ href: href, text: text });
  });

  // ----- 桌面端：构建 "更多" 下拉 -----
  var moveItems = ['about', 'links', 'photos', 'rss', 'sitemap', 'writing'];
  var itemsToMove = [];
  moveItems.forEach(function(name) {
    var el = menu.querySelector('.menu-item-' + name);
    if (el) itemsToMove.push(el);
  });

  if (itemsToMove.length > 0) {
    itemsToMove.forEach(function(el) { el.parentNode.removeChild(el); });

    var banner = document.querySelector('.site-brand-container') ||
                 document.querySelector('.header-inner') ||
                 document.querySelector('.header');
    if (banner) {
      var navMore = document.createElement('div');
      navMore.id = 'nav-more-ready';
      navMore.className = 'nav-more';

      var toggle = document.createElement('span');
      toggle.className = 'nav-more-toggle';
      toggle.innerHTML = '更多<span class="arrow">&#9660;</span>';

      var dropdown = document.createElement('ul');
      dropdown.className = 'nav-more-menu';
      itemsToMove.forEach(function(el) { dropdown.appendChild(el); });

      navMore.appendChild(toggle);
      navMore.appendChild(dropdown);
      banner.appendChild(navMore);

      toggle.addEventListener('click', function(e) {
        e.stopPropagation();
        navMore.classList.toggle('is-open');
        toggle.classList.toggle('is-open');
      });

      document.addEventListener('click', function(e) {
        if (!navMore.contains(e.target)) {
          navMore.classList.remove('is-open');
          toggle.classList.remove('is-open');
        }
      });
    }
  }

  // ----- 移动端：完整菜单 -----
  var mobileMenu = document.createElement('nav');
  mobileMenu.className = 'mobile-full-menu';

  mobileLinks.forEach(function(item) {
    var a = document.createElement('a');
    a.setAttribute('href', item.href);
    a.textContent = item.text;
    mobileMenu.appendChild(a);
  });

  var siteNav = document.querySelector('.site-nav');
  var target = siteNav && siteNav.parentNode ? siteNav.parentNode : menu.parentNode;
  if (target) target.appendChild(mobileMenu);
});
</script>
