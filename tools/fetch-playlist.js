/**
 * 构建时预抓取网易云歌单元数据
 * 运行: node tools/fetch-playlist.js
 *   1. 从 Meting API 拉取歌单（歌名、歌手、封面等）
 *   2. 音频 URL 添加高码率参数 &br=999000（支持完整音频的歌曲返回完整文件）
 *   3. 保存到 source/music/playlist.json
 *   4. 播放器直接读本地 JSON，无需运行时调 API
 */

const fs = require('fs');
const path = require('path');
const https = require('https');

const PLAYLIST_ID = '4892707946';
const API_BASE = 'https://api.injahow.cn/meting/';
const OUTPUT_JSON = path.join(__dirname, '..', 'source', 'music', 'playlist.json');

function fetch(url) {
  return new Promise((resolve, reject) => {
    https.get(url, { timeout: 30000 }, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve(data));
    }).on('error', reject).on('timeout', function() {
      this.destroy();
      reject(new Error('Timeout'));
    });
  });
}

async function main() {
  console.log(`Fetching playlist ${PLAYLIST_ID}...`);

  const apiUrl = `${API_BASE}?server=netease&type=playlist&id=${PLAYLIST_ID}`;
  let data;
  try {
    data = JSON.parse(await fetch(apiUrl));
  } catch (e) {
    console.error(`Failed: ${e.message}`);
    process.exit(1);
  }

  const playlist = data.map(s => ({
    name: s.name,
    artist: s.artist,
    // 添加高码率参数，让支持完整音频的歌曲返回全曲而非30秒试听
    url: `${API_BASE}?server=netease&type=url&id=${s.url.split('id=').pop()}&br=999000`,
    cover: s.pic,
    lrc: s.lrc
  }));

  fs.writeFileSync(OUTPUT_JSON, JSON.stringify(playlist, null, 2), 'utf-8');
  console.log(`Done: ${playlist.length} songs saved to source/music/playlist.json`);
}

main().catch(console.error);
