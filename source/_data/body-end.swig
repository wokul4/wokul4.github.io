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
