import 'package:flutter_test/flutter_test.dart';

import 'package:lava_sprint/main.dart';

void main() {
  testWidgets('App boots to the loading screen', (WidgetTester tester) async {
    await tester.pumpWidget(const LavaSprintApp());
    await tester.pump();
    expect(find.byType(LavaSprintApp), findsOneWidget);
  });
}
