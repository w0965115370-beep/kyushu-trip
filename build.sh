#!/bin/zsh
# 改完任何檔案後跑一次再推上去：重新產生 sw.js 的檔案清單和版本，手機才會更新
cd ${0:A:h}
python3 - <<'P'
import glob,hashlib,json
fs=sorted(['index.html','manifest.webmanifest','icon-180.png','icon-512.png','cover.webp']+glob.glob('vendor/*.*')+glob.glob('tiles/*/*/*.png'))
fs=[f for f in fs if not f.endswith('.txt')]
h=hashlib.sha256(b''.join(open(f,'rb').read() for f in fs)).hexdigest()[:10]
open('sw.js','w').write('''// 由 build.sh 產生，不要手改
const CACHE='kyushu-%s',FILES=%s;
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES.map(f=>new Request(f,{cache:'reload'})))).then(()=>self.skipWaiting())));
// 同網域還有別的網頁，只清自己的舊快取
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith('kyushu-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET'||new URL(e.request.url).origin!==location.origin)return;
  e.respondWith(caches.open(CACHE).then(c=>c.match(e.request.mode==='navigate'?'index.html':e.request,{ignoreSearch:true})).then(r=>r||fetch(e.request)));
});
'''%(h,json.dumps(fs)))
print(h,len(fs),'files')
P
