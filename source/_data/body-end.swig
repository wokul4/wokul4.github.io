<style>
.aplayer-fixed {
  z-index: 9999 !important;
}
</style>

<script src="https://cdn.jsdelivr.net/npm/aplayer/dist/APlayer.min.js"></script>
<div id="aplayer-container"></div>
<script>
(function() {
  function init(localData) {
    if (typeof APlayer === 'undefined') {
      setTimeout(function() { init(localData); }, 500);
      return;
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
    } catch(e) {
      console.error('APlayer:', e);
    }
  }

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
