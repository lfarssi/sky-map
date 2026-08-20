import 'package:flutter_test/flutter_test.dart';
import 'package:sky_map/main.dart';

void main() {
  testWidgets('SkyMapApp initializes smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SkyMapApp());
    expect(find.byType(SkyMapApp), findsOneWidget);
  });
}
