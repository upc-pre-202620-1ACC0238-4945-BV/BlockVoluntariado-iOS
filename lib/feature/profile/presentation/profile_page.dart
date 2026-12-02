import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/peru_districts.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/auth/infrastructure/auth_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/evaluacion_api.dart';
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
  List<ReviewItem> _orgReviews = [];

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
        List<ReviewItem> reviews = [];
        try {
          reviews =
              await getIt<EvaluacionApi>().getReviewsByTarget(session.userId);
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _orgProfile = org;
          _orgReviews = reviews;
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

  static const _causeOptions = [
    'Medio Ambiente',
    'Educación',
    'Salud y Bienestar',
    'Comunidad',
    'Animales',
    'Tecnología',
    'Arte y Cultura',
    'Ayuda Humanitaria',
  ];

  static const _availabilityOptions = [
    'Fines de semana',
    'Tardes entre semana',
    'Mañanas',
    'Tiempo completo',
    'Horario flexible',
  ];

  static const _modalityOptions = [
    'Presencial',
    'Virtual',
    'Híbrido',
  ];

  Future<void> _editProfile(AppSettings settings) async {
    final current = _profile;
    if (current == null) return;

    final firstCtrl = TextEditingController(text: current.firstName);
    final lastCtrl = TextEditingController(text: current.lastName);
    final dniCtrl = TextEditingController(text: current.dniDocument);
    final universityCtrl = TextEditingController(text: current.universityName);
    final codeCtrl = TextEditingController(text: current.studentCode);
    final phoneCtrl = TextEditingController(text: current.phoneNumber);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(settings.t('Edit Profile', 'Editar perfil')),
        content: SingleChildScrollView(
          child: Column(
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
                controller: dniCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: settings.t('DNI / ID Document', 'DNI'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: universityCtrl,
                decoration: InputDecoration(
                  labelText: settings.t('University', 'Universidad'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeCtrl,
                decoration: InputDecoration(
                  labelText: settings.t('Student ID', 'Código de estudiante'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: settings.t('Phone', 'Teléfono'),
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
              try {
                final updated = await getIt<ProfileApi>().updateProfile(
                  VolunteerProfile(
                    id: current.id,
                    userId: current.userId,
                    firstName: firstCtrl.text.trim(),
                    lastName: lastCtrl.text.trim(),
                    dniDocument: dniCtrl.text.trim(),
                    universityName: universityCtrl.text.trim(),
                    studentCode: codeCtrl.text.trim(),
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

  Future<void> _editPreferences(AppSettings settings) async {
    final current = _profile;
    if (current == null) return;

    final selectedCauses = <String>{...current.causes};
    final allCauseChoices = <String>{..._causeOptions, ...current.causes}.toList();

    final availChoices = <String>{
      ..._availabilityOptions,
      if (current.availability.trim().isNotEmpty) current.availability.trim(),
    }.toList();
    String selectedAvailability = current.availability.trim().isNotEmpty
        ? current.availability.trim()
        : _availabilityOptions.first;

    final modChoices = <String>{
      ..._modalityOptions,
      if (current.preferredModality.trim().isNotEmpty)
        current.preferredModality.trim(),
    }.toList();
    String selectedModality = current.preferredModality.trim().isNotEmpty
        ? current.preferredModality.trim()
        : _modalityOptions.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            settings.t('Volunteering Preferences', 'Preferencias de voluntariado'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  settings.t('Causes of interest', 'Causas de interés'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: allCauseChoices.map((cause) {
                    final active = selectedCauses.contains(cause);
                    return FilterChip(
                      label: Text(cause, style: const TextStyle(fontSize: 12)),
                      selected: active,
                      onSelected: (checked) {
                        setDialogState(() {
                          if (checked) {
                            selectedCauses.add(cause);
                          } else {
                            selectedCauses.remove(cause);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: selectedAvailability,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: settings.t('Availability', 'Disponibilidad'),
                  ),
                  items: availChoices
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedAvailability = v);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedModality,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: settings.t(
                      'Preferred modality',
                      'Modalidad preferida',
                    ),
                  ),
                  items: modChoices
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedModality = v);
                    }
                  },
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
                try {
                  final updated = await getIt<ProfileApi>().updatePreferences(
                    volunteerId: current.id,
                    causes: selectedCauses.toList(),
                    availability: selectedAvailability,
                    preferredModality: selectedModality,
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
                      content: Text(
                        e.toString().replaceFirst('Exception: ', ''),
                      ),
                    ),
                  );
                }
              },
              child: Text(settings.t('Save', 'Guardar')),
            ),
          ],
        ),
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
              const BvNotificationBellAction(),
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
                            Text(
                              settings.t(
                                'Student Ratings (${_orgReviews.length})',
                                'Calificaciones de estudiantes (${_orgReviews.length})',
                              ),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_orgReviews.isEmpty)
                              BvInsetGroup(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Text(
                                      settings.t(
                                        'No student ratings yet.',
                                        'Aún no has recibido calificaciones de estudiantes.',
                                      ),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              BvInsetGroup(
                                children: _orgReviews.map((review) {
                                  return Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                review.displayAuthor,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: scheme.onSurface,
                                                ),
                                              ),
                                            ),
                                            const Icon(
                                              CupertinoIcons.star_fill,
                                              size: 14,
                                              color: BvColors.orange,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${review.score}/5',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: scheme.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (review.evaluadorUsername != null &&
                                            review.evaluadorUsername!
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            '@${review.evaluadorUsername} · ${review.fecha}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ] else ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            review.fecha,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                        if (review.feedback != null &&
                                            review.feedback!.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            review.feedback!,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: scheme.onSurface,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 18),
                          ],
                          if (!isOrg && profile != null) ...[
                            BvInsetGroup(
                              children: [
                                _KeyValueRow(
                                  label: 'DNI',
                                  value: profile.dniDocument,
                                ),
                                _KeyValueRow(
                                  label:
                                      settings.t('University', 'Universidad'),
                                  value: profile.universityName,
                                ),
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
                                  label: settings.t(
                                    'Availability',
                                    'Disponibilidad',
                                  ),
                                  value: profile.availability,
                                ),
                                _KeyValueRow(
                                  label: settings.t('Format', 'Modalidad'),
                                  value: profile.preferredModality,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _editProfile(settings),
                                    child: Text(
                                      settings.t(
                                        'Edit Data',
                                        'Editar datos',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _editPreferences(settings),
                                    child: Text(
                                      settings.t(
                                        'Preferences',
                                        'Preferencias',
                                      ),
                                    ),
                                  ),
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
