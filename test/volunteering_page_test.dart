import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/volunteering_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('VolunteeringPage renders form fields and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme(const TextTheme()).light(),
        home: const VolunteeringPage(),
      ),
    );

    expect(find.text('Crear Voluntariado'), findsOneWidget);
    expect(find.text('Título del Voluntariado'), findsOneWidget);
    expect(find.text('Descripción detallada'), findsOneWidget);
    expect(find.text('Ubicación / Modalidad'), findsOneWidget);
    expect(find.text('Vacantes'), findsOneWidget);
    expect(find.text('Publicar Voluntariado'), findsOneWidget);
  });
}
