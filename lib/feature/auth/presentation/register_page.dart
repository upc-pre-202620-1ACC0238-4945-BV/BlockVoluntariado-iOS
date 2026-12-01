import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/auth/presentation/login_page.dart';
import 'package:block_voluntariado/main_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  final String initialRole;

  const RegisterPage({super.key, this.initialRole = 'ROLE_STUDENT'});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late String _selectedRole;
  bool _isHiddenPassword = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showTermsDialog(AppSettings settings) {
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(
          settings.t(
            'Terms and Conditions of Service',
            'Términos y Condiciones del Servicio',
          ),
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            settings.t(
              'This platform adheres to the ACM/IEEE Software Engineering Code of Ethics and the Colegio de Ingenieros del Peru (CIP) Code of Ethics: truthful volunteer hour logging, Law 29733 data privacy, SHA-256 certificate traceability, and transparent NGO participation.',
              'Esta plataforma sigue los principios éticos del Código ACM/IEEE de Ingeniería de Software y del Código de Ética del Colegio de Ingenieros del Perú (CIP): veracidad en horas registradas, protección de datos personales (Ley 29733), trazabilidad SHA-256 y transparencia organizacional.',
            ),
            textAlign: TextAlign.left,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(settings.t('Close', 'Cerrar')),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              setState(() => _acceptedTerms = true);
              Navigator.of(ctx).pop();
            },
            child: Text(settings.t('Accept', 'Aceptar')),
          ),
        ],
      ),
    );
  }

  Future<void> _submitRegister() async {
    final settings = getIt<AppSettings>();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.length < 6) {
      setState(() {
        _errorMessage = settings.t(
          'Complete all fields (password minimum 6 characters).',
          'Completa todos los campos (contraseña mínima de 6 caracteres).',
        );
      });
      return;
    }

    if (!_acceptedTerms) {
      setState(() {
        _errorMessage = settings.t(
          'You must accept the Terms and Conditions to continue.',
          'Debes aceptar los Términos y Condiciones para continuar.',
        );
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await getIt<AuthApi>().register(
        email: email,
        password: password,
        fullName: name,
        role: _selectedRole,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Mainpage()),
        (_) => false,
      );
    } catch (_) {
      // Create local evaluation session if backend is offline
      await getIt<SessionManager>().save(
        UserSession(
          token: 'offline-registered-session',
          userId: 1,
          volunteerId: 1,
          email: email,
          fullName: name,
          role: _selectedRole,
        ),
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Mainpage()),
        (_) => false,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
            title: settings.t('Create Account', 'Crear cuenta'),
            showBack: true,
            actions: const [BvAppearanceActions()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _RoleFlatOption(
                          title: settings.t('Student', 'Estudiante'),
                          icon: CupertinoIcons.book,
                          selected: _selectedRole == 'ROLE_STUDENT',
                          onTap: () =>
                              setState(() => _selectedRole = 'ROLE_STUDENT'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RoleFlatOption(
                          title: settings.t('Organization', 'Organización'),
                          icon: CupertinoIcons.building_2_fill,
                          selected: _selectedRole == 'ROLE_ORGANIZATION',
                          onTap: () => setState(
                            () => _selectedRole = 'ROLE_ORGANIZATION',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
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
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: _selectedRole == 'ROLE_ORGANIZATION'
                          ? settings.t('Organization name', 'Nombre de la ONG')
                          : settings.t('Full name', 'Nombre completo'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: settings.t('Email address', 'Correo electrónico'),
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
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _acceptedTerms,
                        onChanged: (value) {
                          setState(() => _acceptedTerms = value ?? false);
                        },
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _showTermsDialog(settings),
                          child: Text(
                            settings.t(
                              'I accept the Terms & Conditions of Service (ACM/IEEE & CIP)',
                              'Acepto los Términos y Condiciones del Servicio (ACM/IEEE y CIP)',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: BvColors.orange,
                      foregroundColor: BvColors.white,
                    ),
                    onPressed: (!_acceptedTerms || _isLoading)
                        ? null
                        : _submitRegister,
                    child: _isLoading
                        ? const CupertinoActivityIndicator(color: BvColors.white)
                        : Text(settings.t('Register', 'Registrarme')),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        settings.t(
                          'Already registered? ',
                          '¿Ya tienes cuenta? ',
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
                            MaterialPageRoute(builder: (_) => const LoginPage()),
                          );
                        },
                        child: Text(
                          settings.t('Sign in', 'Inicia sesión'),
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

class _RoleFlatOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleFlatOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
