import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/auth/presentation/register_page.dart';
import 'package:block_voluntariado/main_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isHiddenPassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final settings = getIt<AppSettings>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = settings.t(
          'Enter both your email and password.',
          'Ingresa tu correo y contraseña.',
        );
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await getIt<AuthApi>().signIn(email: email, password: password);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Mainpage()),
        (_) => false,
      );
    } catch (_) {
      // Allow local offline evaluation session with the seeded demo credentials
      if (email == 'volunteer@upc.edu.pe' && password == 'Demo123!') {
        await getIt<SessionManager>().save(
          const UserSession(
            token: 'offline-demo-session',
            userId: 1,
            volunteerId: 1,
            email: 'volunteer@upc.edu.pe',
            fullName: 'Sebastian Tavara',
            role: 'ROLE_STUDENT',
          ),
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const Mainpage()),
          (_) => false,
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _errorMessage = settings.t(
          'Could not sign in. Verify your backend connection or use Demo Credentials.',
          'No se pudo iniciar sesión. Verifica el servidor o usa las credenciales Demo.',
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _fillDemoCredentials() {
    _emailController.text = 'volunteer@upc.edu.pe';
    _passwordController.text = 'Demo123!';
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Sign in', 'Iniciar sesión'),
            showBack: true,
            actions: const [BvAppearanceActions()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outlineVariant, width: 1),
                      ),
                      child: Icon(
                        CupertinoIcons.person,
                        size: 32,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    settings.t(
                      'Welcome back',
                      'Bienvenido de nuevo',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    settings.t(
                      'Sign in to explore opportunities and track verified hours.',
                      'Ingresa para descubrir convocatorias y acreditar horas.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 22),
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: scheme.error, width: 0.5),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: settings.t('Email address', 'Correo institucional'),
                      hintText: 'volunteer@upc.edu.pe',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: _isHiddenPassword,
                    decoration: InputDecoration(
                      labelText: settings.t('Password', 'Contraseña'),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _isHiddenPassword = !_isHiddenPassword);
                        },
                        icon: Icon(
                          _isHiddenPassword
                              ? CupertinoIcons.eye_slash
                              : CupertinoIcons.eye,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _fillDemoCredentials,
                      child: Text(
                        settings.t('Use demo account', 'Llenar con cuenta demo'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: BvColors.orange,
                      foregroundColor: BvColors.white,
                    ),
                    onPressed: _isLoading ? null : _submitLogin,
                    child: _isLoading
                        ? const CupertinoActivityIndicator(color: BvColors.white)
                        : Text(settings.t('Sign in', 'Iniciar sesión')),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        settings.t(
                          'New to BlockVoluntariado? ',
                          '¿Aún no tienes cuenta? ',
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterPage()),
                          );
                        },
                        child: Text(
                          settings.t('Register', 'Regístrate'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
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
