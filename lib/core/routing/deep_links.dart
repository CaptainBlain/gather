import 'routes.dart';

/// Turns links that arrive from outside the app into in app locations.
///
/// Two forms open an event:
///
/// - `gather://event/<id>`, the custom scheme registered on iOS and Android.
/// - `https://<host>/events/<id>`, the address the web build uses. The path is
///   already an in app location, so only the scheme and host are dropped.
abstract final class DeepLinks {
  static const scheme = 'gather';

  /// The in app location for [uri], or `null` when it already is one.
  ///
  /// A `gather://` link the app does not recognise opens Discover rather than
  /// an error page.
  static String? resolve(Uri uri) {
    if (uri.scheme == scheme) {
      // In gather://event/<id> the word "event" is parsed as the host.
      final segments = [
        uri.host,
        ...uri.pathSegments,
      ].where((segment) => segment.isNotEmpty).toList();
      return switch (segments) {
        ['event', final id] => Routes.event(id),
        _ => Routes.discover,
      };
    }
    if (uri.isScheme('https') || uri.isScheme('http')) {
      final path = uri.path.isEmpty ? '/' : uri.path;
      return path == '/' ? Routes.discover : path;
    }
    return null;
  }
}
