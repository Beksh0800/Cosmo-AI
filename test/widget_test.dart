import 'package:flutter_test/flutter_test.dart';
import 'package:cosmo_ai_mvp/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const CosmoAIApp());
    expect(find.text('Cosmo AI - Баптаулар'), findsOneWidget);
  });
}
