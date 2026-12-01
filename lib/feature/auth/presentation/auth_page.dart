import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/presentation/login_page.dart';
import 'package:block_voluntariado/feature/auth/presentation/register_page.dart';
import 'package:flutter/material.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Account Access', 'Acceso a cuenta'),
            showBack: true,
            actions: const [BvAppearanceActions()],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Center(
                    child: Image.asset(
                      'assets/images/LogoBlockVoluntariado2.png',
                      height: 88,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'BlockVoluntariado',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    settings.t(
                      'Choose how you want to participate in our university network.',
                      'Elige cómo deseas participar en la red universitaria.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: BvColors.orange,
                      foregroundColor: BvColors.white,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const RegisterPage(initialRole: 'ROLE_STUDENT'),
                        ),
                      );
                    },
                    child: Text(
                      settings.t(
                        'Register as Student',
                        'Registrarse como Voluntario',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterPage(
                            initialRole: 'ROLE_ORGANIZATION',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      settings.t(
                        'Register as Organization',
                        'Registrarse como ONG',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
                    child: Text(settings.t('Sign in', 'Iniciar sesión')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
