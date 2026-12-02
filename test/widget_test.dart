import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/app.dart';

void main() {
  testWidgets('shows the bottom navigation', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GatherApp(useGoogleFonts: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Bookings'), findsOneWidget);
  });
}
