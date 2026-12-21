// Cho app mở được khi mất mạng. Trang của app: lấy bản mới khi có mạng, dùng bản đã lưu khi mất mạng.
const C = 'tientro-v5';
const SHELL = ['./', 'index.html', 'config.js', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(C).then(c => c.addAll(SHELL))); self.skipWaiting(); });
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== C).map(k => caches.delete(k)))));
  self.clients.claim();
});
self.addEventListener('fetch', e => {
  const req = e.request, u = new URL(req.url);
  if (req.method !== 'GET' || u.hostname.endsWith('supabase.co')) return; // dữ liệu luôn lấy trực tiếp
  const lib = u.hostname === 'cdn.jsdelivr.net' || u.hostname.startsWith('fonts.');
  if (u.origin !== location.origin && !lib) return;
  e.respondWith(lib
    ? caches.match(req).then(r => r || fetch(req).then(res => { const cp = res.clone(); caches.open(C).then(c => c.put(req, cp)); return res; }))
    : fetch(req).then(res => { const cp = res.clone(); caches.open(C).then(c => c.put(req, cp)); return res; })
        .catch(() => caches.match(req).then(r => r || caches.match('./'))));
});
