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

  // 找到低频菜单项
  var moveItems = ['about', 'links', 'photos', 'rss', 'sitemap', 'writing'];
  var itemsToMove = [];
  moveItems.forEach(function(name) {
    var el = menu.querySelector('.menu-item-' + name);
    if (el) itemsToMove.push(el);
  });
  if (itemsToMove.length === 0) return;

  // 从菜单中移除
  itemsToMove.forEach(function(el) { el.parentNode.removeChild(el); });

  // 找到横幅容器
  var banner = document.querySelector('.site-brand-container') ||
               document.querySelector('.header-inner') ||
               document.querySelector('.header');
  if (!banner) return;

  // 构建 "更多" 按钮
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

  // 展开/收起
  toggle.addEventListener('click', function(e) {
    e.stopPropagation();
    navMore.classList.toggle('is-open');
    toggle.classList.toggle('is-open');
  });

  // 点击外部关闭
  document.addEventListener('click', function(e) {
    if (!navMore.contains(e.target)) {
      navMore.classList.remove('is-open');
      toggle.classList.remove('is-open');
    }
  });
});
</script>

<!-- 背景切换器 -->
<script>
document.addEventListener('DOMContentLoaded', function () {
  if (document.querySelector('.bg-switcher')) return;

  var STORAGE_KEY = 'site-background';

  var backgrounds = [
    { name: '默认', value: 'default', url: '/images/星之终途 (6).jpg' },
    { name: '背景 1', value: 'bg-1', url: '/images/backgrounds/bg-1.jpg' },
    { name: '背景 2', value: 'bg-2', url: '/images/backgrounds/bg-2.jpg' },
    { name: '背景 3', value: 'bg-3', url: '/images/backgrounds/bg-3.jpg' },
    { name: '背景 4', value: 'bg-4', url: '/images/backgrounds/恋狱～月狂病FHD (8).jpg' },
    { name: '背景 5', value: 'bg-5', url: '/images/backgrounds/恋狱～月狂病FHD (17).jpg' },
    { name: '背景 6', value: 'bg-6', url: '/images/backgrounds/恋狱～月狂病FHD (19).jpg' },
    { name: '背景 7', value: 'bg-7', url: '/images/backgrounds/流星世界演绎者雪纺・迈克杜格尔 (4).jpg' },
    { name: '背景 8', value: 'bg-8', url: '/images/backgrounds/bg-1.jpg' },
    { name: '背景 9', value: 'bg-9', url: '/images/backgrounds/bg-2.jpg' }
  ];

  function getStorage() {
    try { return localStorage.getItem(STORAGE_KEY); } catch (e) { return null; }
  }

  function setStorage(val) {
    try { localStorage.setItem(STORAGE_KEY, val); } catch (e) {}
  }

  function findBg(val) {
    for (var i = 0; i < backgrounds.length; i++) {
      if (backgrounds[i].value === val) return backgrounds[i];
    }
    return backgrounds[0];
  }

  function applyBg(value) {
    var bg = findBg(value);
    document.documentElement.style.setProperty('--site-bg-image', "url('" + bg.url + "')");
    var opts = document.querySelectorAll('.bg-switcher-option');
    for (var i = 0; i < opts.length; i++) {
      opts[i].classList.toggle('is-active', opts[i].getAttribute('data-bg') === bg.value);
    }
    setStorage(bg.value);
  }

  var switcher = document.createElement('div');
  switcher.className = 'bg-switcher';

  var toggle = document.createElement('button');
  toggle.className = 'bg-switcher-toggle';
  toggle.type = 'button';
  toggle.textContent = '背景';

  var panel = document.createElement('div');
  panel.className = 'bg-switcher-panel';

  for (var i = 0; i < backgrounds.length; i++) {
    (function(bg) {
      var opt = document.createElement('button');
      opt.className = 'bg-switcher-option';
      opt.type = 'button';
      opt.setAttribute('data-bg', bg.value);
      opt.textContent = bg.name;
      opt.addEventListener('click', function () {
        applyBg(bg.value);
        switcher.classList.remove('is-open');
      });
      panel.appendChild(opt);
    })(backgrounds[i]);
  }

  toggle.addEventListener('click', function (e) {
    e.stopPropagation();
    switcher.classList.toggle('is-open');
  });

  switcher.addEventListener('click', function (e) { e.stopPropagation(); });

  document.addEventListener('click', function () {
    switcher.classList.remove('is-open');
  });

  switcher.appendChild(toggle);
  switcher.appendChild(panel);
  document.body.appendChild(switcher);

  applyBg(getStorage() || 'default');
});
</script>
