// Stash Journal offline support: keeps the app, its libraries and viewed photos on the phone.
const CACHE = "sj-v1.4.8";
self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(["./", "./index.html", "./catalog.js"])).catch(() => { }));
  self.skipWaiting();
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
const keep = (req, res) => { if (res && (res.ok || res.type === "opaque")) { const cp = res.clone(); caches.open(CACHE).then(c => c.put(req, cp)); } return res; };
self.addEventListener("fetch", e => {
  const req = e.request; if (req.method !== "GET") return;
  const u = new URL(req.url);
  if (u.origin === location.origin) {
    // the app itself: newest version when online, saved copy when offline
    e.respondWith(fetch(req).then(r => keep(req, r)).catch(() => caches.match(req, { ignoreSearch: true }).then(m => m || caches.match("./index.html"))));
  } else if (u.hostname === "cdn.jsdelivr.net" || u.pathname.includes("/storage/v1/object/public/")) {
    // libraries, fonts and photos never change at the same address
    e.respondWith(caches.match(req).then(m => m || fetch(req).then(r => keep(req, r))));
  }
  // everything else (the database itself) always goes to the network
});
