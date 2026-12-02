// Replaces the service worker an earlier build of the web demo registered.
// It takes over at once, deletes the old worker's caches, unregisters itself
// and reloads open tabs so they run the current release from the network.
// tool/deploy_web.sh copies it into build/web after the build.
self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(keys.map((key) => caches.delete(key)));
      await self.registration.unregister();
      const windows = await self.clients.matchAll({ type: 'window' });
      for (const client of windows) client.navigate(client.url);
    })(),
  );
});
