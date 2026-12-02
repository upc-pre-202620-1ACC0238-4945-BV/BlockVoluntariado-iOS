import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/peru_districts.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/profile/domain/organization_profile.dart';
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
  String? _errorMessage;
  VolunteerProfile? _profile;
  OrganizationProfile? _orgProfile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = getIt<SessionManager>().current;
    if (session == null) {
      if (!mounted) return;
      setState(() {
        _profile = null;
        _orgProfile = null;
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    if (session.isOrganization) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      try {
        final org = await getIt<ProfileApi>().getMyOrganizationProfile();
        if (!mounted) return;
        setState(() {
          _orgProfile = org;
          _profile = null;
          _isLoading = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
      return;
    }

    if (session.volunteerId == null) {
      if (!mounted) return;
      setState(() {
        _profile = null;
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profile = await getIt<ProfileApi>().getProfile(session.volunteerId!);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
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
              try {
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
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                  ),
                );
              }
            },
            child: Text(settings.t('Save changes', 'Guardar cambios')),
          ),
        ],
      ),
    );
  }

  Future<void> _editOrganizationProfile(AppSettings settings) async {
    final session = getIt<SessionManager>().current;
    if (session == null) return;
    final current = _orgProfile;

    final nameCtrl = TextEditingController(
      text: current?.organizationName.isNotEmpty == true
          ? current!.organizationName
          : session.fullName,
    );
    final rucCtrl = TextEditingController(text: current?.ruc ?? '');
    final phoneCtrl = TextEditingController(text: current?.phoneNumber ?? '');
    String district =
        current?.district.isNotEmpty == true ? current!.district : 'Lima';
    final addressCtrl = TextEditingController(text: current?.address ?? '');
    final websiteCtrl = TextEditingController(text: current?.website ?? '');
    final descCtrl = TextEditingController(text: current?.description ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            settings.t('Edit NGO Profile', 'Editar perfil de ONG'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t(
                      'Organization name',
                      'Nombre de la organización',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rucCtrl,
                  decoration: const InputDecoration(labelText: 'RUC'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('Phone', 'Teléfono'),
                  ),
                ),
                const SizedBox(height: 10),
                PeruDistrictPickerField(
                  value: district,
                  label: settings.t('District (Peru)', 'Distrito (Perú)'),
                  onChanged: (v) => setDialogState(() => district = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('Address', 'Dirección'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: websiteCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('Website', 'Sitio web'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: settings.t('Description', 'Descripción'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(settings.t('Cancel', 'Cancelar')),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                try {
                  final updated =
                      await getIt<ProfileApi>().updateMyOrganizationProfile(
                    OrganizationProfile(
                      id: current?.id ?? 0,
                      userId: current?.userId ?? session.userId,
                      email: current?.email ?? session.email,
                      organizationName: nameCtrl.text.trim(),
                      ruc: rucCtrl.text.trim(),
                      phoneNumber: phoneCtrl.text.trim(),
                      district: district,
                      address: addressCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      website: websiteCtrl.text.trim(),
                    ),
                  );
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  if (!mounted) return;
                  setState(() => _orgProfile = updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        settings.t(
                          'Organization profile updated.',
                          'Perfil de organización actualizado.',
                        ),
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      content: Text(
                        e.toString().replaceFirst('Exception: ', ''),
                      ),
                    ),
                  );
                }
              },
              child: Text(settings.t('Save changes', 'Guardar cambios')),
            ),
          ],
        ),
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
        final session = getIt<SessionManager>().current;
        final isOrg = session?.isOrganization ?? false;

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Profile', 'Perfil'),
            actions: [
              BvRefreshAction(onRefresh: _load, isLoading: _isLoading),
              if (isOrg || profile != null)
                CupertinoButton(
                  padding: const EdgeInsets.only(right: 14),
                  onPressed: () => isOrg
                      ? _editOrganizationProfile(settings)
                      : _editProfile(settings),
                  child: Icon(
                    CupertinoIcons.pencil,
                    size: 19,
                    color: scheme.primary,
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: _isLoading
                ? const Center(child: CupertinoActivityIndicator())
                : (!isOrg && profile == null)
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _errorMessage ??
                                    settings.t(
                                      'Could not load profile.',
                                      'No se pudo cargar el perfil.',
                                    ),
                                textAlign: TextAlign.center,
                                style: TextStyle(color: scheme.error),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: _load,
                                child: Text(settings.t('Retry', 'Reintentar')),
                              ),
                              const SizedBox(height: 12),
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
                      )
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
                                isOrg
                                    ? CupertinoIcons.building_2_fill
                                    : CupertinoIcons.person,
                                size: 36,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isOrg
                                ? (_orgProfile?.organizationName.isNotEmpty == true
                                    ? _orgProfile!.organizationName
                                    : (session?.fullName ?? 'Organization'))
                                : profile!.fullName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isOrg
                                ? '${_orgProfile?.email.isNotEmpty == true ? _orgProfile!.email : (session?.email ?? '')} · ${settings.t('NGO Account', 'Cuenta ONG')}'
                                : '${profile!.universityName} · ${profile.accumulatedHours} ${settings.t('hours', 'horas')}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (isOrg) ...[
                            BvInsetGroup(
                              children: [
                                _KeyValueRow(
                                  label: 'RUC',
                                  value: _orgProfile?.ruc.isNotEmpty == true
                                      ? _orgProfile!.ruc
                                      : settings.t('Not set', 'Sin registrar'),
                                ),
                                _KeyValueRow(
                                  label: settings.t('Phone', 'Teléfono'),
                                  value: _orgProfile?.phoneNumber.isNotEmpty == true
                                      ? _orgProfile!.phoneNumber
                                      : settings.t('Not set', 'Sin registrar'),
                                ),
                                _KeyValueRow(
                                  label: settings.t('District', 'Distrito'),
                                  value: _orgProfile?.district.isNotEmpty == true
                                      ? _orgProfile!.district
                                      : 'Lima',
                                ),
                                _KeyValueRow(
                                  label: settings.t('Address', 'Dirección'),
                                  value: _orgProfile?.address.isNotEmpty == true
                                      ? _orgProfile!.address
                                      : settings.t('Not set', 'Sin registrar'),
                                ),
                                if (_orgProfile?.website.isNotEmpty == true)
                                  _KeyValueRow(
                                    label: settings.t('Website', 'Sitio web'),
                                    value: _orgProfile!.website,
                                  ),
                                if (_orgProfile?.description.isNotEmpty == true)
                                  _KeyValueRow(
                                    label: settings.t('About', 'Descripción'),
                                    value: _orgProfile!.description,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _editOrganizationProfile(settings),
                              child: Text(
                                settings.t(
                                  'Edit NGO Profile',
                                  'Editar perfil de ONG',
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],
                          if (!isOrg && profile != null) ...[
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
                          ],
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
