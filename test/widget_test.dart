import 'package:flutter_test/flutter_test.dart';
import 'package:map_demo/main.dart';

void main() {
  testWidgets('open_map demo renders', (tester) async {
    await tester.pumpWidget(const MapDemoApp());
    expect(find.text('open_map demo'), findsOneWidget);
  });
}
