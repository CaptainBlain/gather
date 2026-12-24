import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web addresses without a #, so /events/<id> can be shared. Does nothing on
  // iOS and Android.
  usePathUrlStrategy();
  final overrides = await appOverrides(bundle: rootBundle);
  if (kIsWeb) await _loadFonts();
  runApp(ProviderScope(overrides: overrides, child: const GatherApp()));
}

/// In the browser, waits for the brand fonts before the first frame.
///
/// Chips and buttons measured with a fallback face can otherwise keep their
/// narrower size once the real font arrives, clipping their labels. Building
/// the themes requests every face the app uses; a slow or failed download
/// falls back to the system font rather than holding the app back.
Future<void> _loadFonts() async {
  try {
    await GoogleFonts.pendingFonts([
      AppTheme.light(),
      AppTheme.dark(),
    ]).timeout(const Duration(seconds: 4));
  } on Object catch (error) {
    debugPrint('Brand fonts did not load: $error');
  }
}
