import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/theme/app_theme.dart';
import 'package:gather/core/theme/tokens.dart';
import 'package:gather/core/widgets/phone_frame.dart';

void main() {
  Future<Size> pumpFrame(
    WidgetTester tester,
    Size window, {
    bool enabled = true,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late Size seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(useGoogleFonts: false),
        builder: (context, child) =>
            PhoneFrame(enabled: enabled, child: child!),
        home: Builder(
          builder: (context) {
            seen = MediaQuery.sizeOf(context);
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

    expect(find.byKey(const ValueKey('phone-frame')), findsNothing);
    expect(seen, const Size(390, 844));
  });

  testWidgets('a wide window centres the app in a phone width column', (
    tester,
  ) async {
    final seen = await pumpFrame(tester, const Size(1440, 900));

    expect(find.byKey(const ValueKey('phone-frame')), findsOneWidget);
    expect(seen.width, Sizes.phoneFrameWidth);
    expect(seen.height, 900 - Insets.xxl * 2);
    expect(find.text('Find your people'), findsOneWidget);
  });

  testWidgets('a medium window shows the column without the introduction', (
    tester,
  ) async {
    await pumpFrame(tester, const Size(800, 1000));

    expect(find.byKey(const ValueKey('phone-frame')), findsOneWidget);
    expect(find.text('Find your people'), findsNothing);
  });

  testWidgets('the frame can be switched off', (tester) async {
    final seen = await pumpFrame(tester, const Size(1440, 900), enabled: false);

    expect(find.byKey(const ValueKey('phone-frame')), findsNothing);
    expect(seen, const Size(1440, 900));
  });
}
