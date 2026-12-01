import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/profile/domain/volunteer_profile.dart';
import 'package:block_voluntariado/feature/profile/infrastructure/profile_api.dart';
import 'package:block_voluntariado/onboarding/onboarding_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  bool _pushAlerts = true;
  bool _causeAlerts = true;
  VolunteerProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final volunteerId = getIt<SessionManager>().current?.volunteerId ?? 1;
    final profile = await getIt<ProfileApi>().getProfile(volunteerId);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  Future<void> _editProfile(AppSettings settings) async {
    final current = _profile;
    if (current == null) return;

    final firstCtrl = TextEditingController(text: current.firstName);
    final lastCtrl = TextEditingController(text: current.lastName);
    final phoneCtrl = TextEditingController(text: current.phoneNumber);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(settings.t('Edit Profile', 'Editar perfil')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstCtrl,
              decoration: InputDecoration(
                labelText: settings.t('First name', 'Nombre'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: lastCtrl,
              decoration: InputDecoration(
                labelText: settings.t('Last name', 'Apellidos'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              decoration: InputDecoration(
                labelText: settings.t('Phone', 'Teléfono'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(settings.t('Cancel', 'Cancelar')),
          ),
          FilledButton(
            onPressed: () async {
              final updated = await getIt<ProfileApi>().updateProfile(
                VolunteerProfile(
                  id: current.id,
                  userId: current.userId,
                  firstName: firstCtrl.text.trim(),
                  lastName: lastCtrl.text.trim(),
                  dniDocument: current.dniDocument,
                  universityName: current.universityName,
                  studentCode: current.studentCode,
                  phoneNumber: phoneCtrl.text.trim(),
                  accumulatedHours: current.accumulatedHours,
                  causes: current.causes,
                  availability: current.availability,
                  preferredModality: current.preferredModality,
                ),
              );
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (!mounted) return;
              setState(() => _profile = updated);
            },
            child: Text(settings.t('Save changes', 'Guardar cambios')),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    await getIt<AuthApi>().signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Onboarding()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final profile = _profile;

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Profile', 'Perfil'),
            actions: [
              CupertinoButton(
                padding: const EdgeInsets.only(right: 14),
                onPressed: () => _editProfile(settings),
                child: Icon(
                  CupertinoIcons.pencil,
                  size: 19,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: _isLoading || profile == null
                ? const Center(child: CupertinoActivityIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: scheme.outlineVariant,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            CupertinoIcons.person,
                            size: 36,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profile.fullName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${profile.universityName} · ${profile.accumulatedHours} ${settings.t('hours', 'horas')}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      BvInsetGroup(
                        children: [
                          _KeyValueRow(
                            label: settings.t('Student ID', 'Código'),
                            value: profile.studentCode,
                          ),
                          _KeyValueRow(
                            label: settings.t('Phone', 'Teléfono'),
                            value: profile.phoneNumber,
                          ),
                          _KeyValueRow(
                            label: settings.t('Causes', 'Causas'),
                            value: profile.causes.isEmpty
                                ? settings.t('Not set', 'Sin especificar')
                                : profile.causes.join(', '),
                          ),
                          _KeyValueRow(
                            label: settings.t('Format', 'Modalidad'),
                            value: profile.preferredModality,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      BvInsetGroup(
                        children: [
                          _SwitchRow(
                            label: settings.t('Dark appearance', 'Modo oscuro'),
                            value: settings.isDarkMode,
                            onChanged: (v) => settings.setDarkMode(v),
                          ),
                          _SwitchRow(
                            label: settings.t(
                              'Spanish language (es_419)',
                              'Idioma Español (es_419)',
                            ),
                            value: settings.isSpanish,
                            onChanged: (_) => settings.toggleLanguage(),
                          ),
                          _SwitchRow(
                            label: settings.t(
                              'Push notifications',
                              'Notificaciones Push',
                            ),
                            value: _pushAlerts,
                            onChanged: (v) => setState(() => _pushAlerts = v),
                          ),
                          _SwitchRow(
                            label: settings.t(
                              'Cause match alerts',
                              'Alertas de causas',
                            ),
                            value: _causeAlerts,
                            onChanged: (v) => setState(() => _causeAlerts = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: scheme.error,
                          side: BorderSide(color: scheme.error, width: 1),
                        ),
                        onPressed: _signOut,
                        child: Text(settings.t('Sign out', 'Cerrar sesión')),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _KeyValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 14.5, color: scheme.onSurface),
            ),
          ),
          CupertinoSwitch(
            value: value,
            activeTrackColor: scheme.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
