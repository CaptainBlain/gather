import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/theme/app_theme.dart';
import 'package:gather/core/theme/tokens.dart';
import 'package:gather/core/widgets/phone_frame.dart';

void main() {
  final frame = find.byKey(const ValueKey('phone-frame'));

  /// Pumps an app inside [PhoneFrame] and returns the [MediaQuery] it sees.
  Future<MediaQueryData> pumpFrame(
    WidgetTester tester,
    Size window, {
    bool enabled = true,
    bool finePointer = true,
    double keyboard = 0,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1
      ..viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);

    late MediaQueryData seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(useGoogleFonts: false),
        builder: (context, child) => PhoneFrame(
          enabled: enabled,
          finePointer: finePointer,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            seen = MediaQuery.of(context);
            return const Scaffold(body: Text('app'));
          },
        ),
      ),
    );
    return seen;
  }

  testWidgets('a phone sized window shows the app edge to edge', (
    tester,
  ) async {
    final seen = await pumpFrame(tester, const Size(390, 844));

    expect(frame, findsNothing);
    expect(seen.size, const Size(390, 844));
  });

  testWidgets('a wide desktop window centres the app in a phone column', (
    tester,
  ) async {
    final seen = await pumpFrame(tester, const Size(1440, 900));

    expect(frame, findsOneWidget);
    expect(seen.size.width, Sizes.phoneFrameWidth);
    expect(seen.size.height, 900 - Insets.xxl * 2);
    expect(find.text('Find your people'), findsOneWidget);
  });

  testWidgets('a medium window shows the column without the introduction', (
    tester,
  ) async {
    await pumpFrame(tester, const Size(800, 1000));

    expect(frame, findsOneWidget);
    expect(find.text('Find your people'), findsNothing);
  });

  testWidgets('a landscape phone gets the app edge to edge', (tester) async {
    // Even with a fine pointer, a landscape phone is too short for the frame.
    final seen = await pumpFrame(tester, const Size(844, 390));

    expect(frame, findsNothing);
    expect(seen.size, const Size(844, 390));
  });

  testWidgets('a touch tablet gets the app edge to edge with its keyboard', (
    tester,
  ) async {
    final seen = await pumpFrame(
      tester,
      const Size(820, 1180),
      finePointer: false,
      keyboard: 400,
    );

    expect(frame, findsNothing);
    expect(seen.size, const Size(820, 1180));
    expect(seen.viewInsets.bottom, 400);
  });

  testWidgets('a keyboard reaches the column only where it overlaps it', (
    tester,
  ) async {
    final seen = await pumpFrame(tester, const Size(1440, 900), keyboard: 400);

    expect(frame, findsOneWidget);
    // The column leaves a 32 px gap below it, so 368 px of the keyboard
    // covers the app.
    expect(seen.viewInsets.bottom, 400 - Insets.xxl);
  });

  testWidgets('the frame can be switched off', (tester) async {
    final seen = await pumpFrame(tester, const Size(1440, 900), enabled: false);

    expect(frame, findsNothing);
    expect(seen.size, const Size(1440, 900));
  });
}
