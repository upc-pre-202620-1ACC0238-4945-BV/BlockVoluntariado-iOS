import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/main_page.dart';
import 'package:block_voluntariado/onboarding/onboarding_page.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  await getIt<AppSettings>().load();
  await getIt<SessionManager>().load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    setupDependencies();
    final settings = getIt<AppSettings>();
    final session = getIt<SessionManager>().current;
    final themeBuilder = const MaterialTheme(TextTheme());

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'BlockVoluntariado',
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          theme: themeBuilder.light(),
          darkTheme: themeBuilder.dark(),
          themeMode: settings.themeMode,
          home: session != null ? const Mainpage() : const Onboarding(),
        );
      },
    );
  }
}
