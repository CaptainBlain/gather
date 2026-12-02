import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/events/presentation/widgets/event_card.dart';
import 'package:gather/features/events/presentation/widgets/event_marker.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows a marker per upcoming event and a card on tap', (
    tester,
  ) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Map');

    expect(find.text('Events near you'), findsOneWidget);
    expect(find.byType(EventMarker), findsNWidgets(3));
    expect(find.byType(EventCard), findsNothing);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is EventMarker && widget.event.title == 'Bouldering social',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Bouldering social'), findsOneWidget);

    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsOneWidget);
  });
}
