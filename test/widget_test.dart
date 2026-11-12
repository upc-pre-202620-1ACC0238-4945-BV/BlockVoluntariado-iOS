import 'package:flutter_test/flutter_test.dart';
import 'package:block_voluntariado/main.dart';

void main() {
  testWidgets('App starts at Onboarding screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('BlockVoluntariado'), findsOneWidget);
    expect(find.text('Empezar'), findsOneWidget);
  });
}
