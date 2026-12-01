import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/feature/auth/presentation/register_page.dart';
import 'package:block_voluntariado/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setupDependencies();
  });

  testWidgets('App starts in English (en_US) at Onboarding and switches to Spanish',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('BlockVoluntariado'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await getIt<AppSettings>().toggleLanguage();
    await tester.pump();

    expect(find.text('Empezar'), findsOneWidget);

    await getIt<AppSettings>().toggleLanguage();
    await tester.pump();
  });

  testWidgets('RegisterPage requires Terms & Conditions acceptance before enabling submit',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).light(),
        home: const RegisterPage(),
      ),
    );

    final submitFinder = find.widgetWithText(FilledButton, 'Register');
    expect(submitFinder, findsOneWidget);
    final initialButton = tester.widget<FilledButton>(submitFinder);
    expect(initialButton.onPressed, isNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final enabledButton = tester.widget<FilledButton>(submitFinder);
    expect(enabledButton.onPressed, isNotNull);
  });
}
