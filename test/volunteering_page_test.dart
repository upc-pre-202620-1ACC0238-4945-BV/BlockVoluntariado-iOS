import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/volunteering_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    setupDependencies();
  });

  testWidgets('VolunteeringPage renders Flat UI form fields in en_US by default',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).light(),
        home: const VolunteeringPage(),
      ),
    );

    expect(find.text('Create Opportunity'), findsOneWidget);
    expect(find.text('Opportunity Title'), findsOneWidget);
    expect(find.text('Detailed Description'), findsOneWidget);
    expect(find.text('Location / Address'), findsOneWidget);
    expect(find.text('Validate address (OpenStreetMap)'), findsOneWidget);
    expect(find.text('Openings'), findsOneWidget);
    expect(find.text('Publish Opportunity'), findsOneWidget);
  });
}
