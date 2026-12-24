/// Route paths in one place so screens never hard code strings.
abstract final class Routes {
  static const discover = '/discover';
  static const map = '/map';
  static const bookings = '/bookings';
  static const profile = '/profile';

  static String event(String id) => '/events/${Uri.encodeComponent(id)}';
  static String bookEvent(String id) => '${event(id)}/book';
}
