{{flutter_js}}
{{flutter_build_config}}

// No service worker: every visit loads the latest release straight from
// Hosting. Browsers that registered one from an earlier build get
// flutter_service_worker.js, which removes itself (see
// tool/web/flutter_service_worker.js).
_flutter.loader.load();
