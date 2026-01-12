import 'package:flutter_test/flutter_test.dart';
import 'package:psm_2/main.dart';

void main() {
  testWidgets('Shows Flutter is working text', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Flutter is working ✅'), findsOneWidget);
  });
}
