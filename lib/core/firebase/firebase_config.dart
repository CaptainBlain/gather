import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase settings, read from compile time defines so no generated config
/// file has to live in the repository.
///
/// Pass them with `--dart-define-from-file=config/firebase.local.json` (see
/// `config/firebase.example.json` and `tool/write_firebase_config.sh`).
abstract final class FirebaseConfig {
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'com.brasslanternstudios.gather',
  );
  static const androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  /// Connect to the local Firebase emulators instead of a real project.
  static const useEmulator = bool.fromEnvironment('FIREBASE_EMULATOR');

  /// Host running the emulators. Android emulators reach the computer
  /// at 10.0.2.2.
  static const emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: 'localhost',
  );

  /// Project id used with the emulators when none is given. The `demo-`
  /// prefix tells the emulators no real project exists.
  static const emulatorProjectId = 'demo-gather';

  static FirebaseOptions get currentPlatform {
    if (useEmulator && projectId.isEmpty) {
      // The emulators accept any well formed values.
      return FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: kIsWeb
            ? '1:1:web:1'
            : defaultTargetPlatform == TargetPlatform.android
            ? '1:1:android:1'
            : '1:1:ios:1',
        messagingSenderId: '1',
        projectId: emulatorProjectId,
        iosBundleId: iosBundleId,
      );
    }

    // Check for the web first: in a browser defaultTargetPlatform reports
    // the visitor's operating system.
    final (apiKey, appId) = kIsWeb
        ? (webApiKey, webAppId)
        : switch (defaultTargetPlatform) {
            TargetPlatform.iOS => (iosApiKey, iosAppId),
            TargetPlatform.android => (androidApiKey, androidAppId),
            final platform => throw UnsupportedError(
              'Gather supports Firebase on iOS, Android and the web, not '
              '$platform.',
            ),
          };
    if (projectId.isEmpty || apiKey.isEmpty || appId.isEmpty) {
      throw StateError(
        'Firebase is not configured. Run with '
        '--dart-define-from-file=config/firebase.local.json, or use '
        'GATHER_BACKEND=memory.',
      );
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket,
      authDomain: kIsWeb && authDomain.isNotEmpty ? authDomain : null,
      iosBundleId: kIsWeb ? null : iosBundleId,
    );
  }
}
