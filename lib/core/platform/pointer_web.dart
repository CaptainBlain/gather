import 'package:web/web.dart' as web;

/// Whether the main input is a precise pointer that can hover, such as a
/// mouse or trackpad, rather than a touch screen.
bool get hasFinePointer =>
    web.window.matchMedia('(hover: hover) and (pointer: fine)').matches;
