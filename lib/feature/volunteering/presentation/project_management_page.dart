import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/applications/domain/application_item.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/certificate_api.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/volunteering/infrastructure/organization_activity_api.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProjectManagementPage extends StatefulWidget {
  final Volunteering project;
  final VoidCallback? onChanged;

  const ProjectManagementPage({
    super.key,
    required this.project,
    this.onChanged,
  });

  @override
  State<ProjectManagementPage> createState() => _ProjectManagementPageState();
}

class _ProjectManagementPageState extends State<ProjectManagementPage> {
  late Volunteering _project;
  bool _isLoading = true;
  bool _isMutating = false;
  String? _errorMessage;
  List<ApplicationItem> _applicants = [];
  OrganizationActivity? _activity;
  List<AttendanceEntry> _attendanceDraft = [];

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final applicants = await getIt<ApplicationApi>()
          .getConvocatoriaApplicants(_project.id);
      OrganizationActivity? activity;
      try {
        activity = await getIt<OrganizationActivityApi>()
            .getOrCreateByConvocatoria(
          convocatoriaId: _project.id,
          titulo: _project.titulo,
          fechaActividad: _project.fecha?.isNotEmpty == true
              ? _project.fecha!
              : DateTime.now().toIso8601String().split('T').first,
        );
      } catch (_) {
        activity = null;
      }

      if (!mounted) return;
      setState(() {
        _applicants = applicants;
        _activity = activity;
        _attendanceDraft = activity?.asistencias ?? [];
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

  Future<void> _runAction(Future<void> Function() action, String successMsg) async {
    setState(() => _isMutating = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMsg)),
      );
      widget.onChanged?.call();
      await _loadAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openEditDialog(AppSettings settings) async {
    final titleCtrl = TextEditingController(text: _project.titulo);
    final descCtrl = TextEditingController(text: _project.descripcion);
    final districtCtrl = TextEditingController(text: _project.distrito);
    final addressCtrl = TextEditingController(text: _project.ubicacion);
    final vacanciesCtrl = TextEditingController(text: _project.totalVacantes);
    final startDateCtrl = TextEditingController(
      text: _project.fecha?.isNotEmpty == true
          ? _project.fecha!
          : DateTime.now().toIso8601String().split('T').first,
    );
    final endDateCtrl = TextEditingController(
      text: _project.endDate.isNotEmpty
          ? _project.endDate
          : startDateCtrl.text,
    );
    final startTimeCtrl = TextEditingController(
      text: _project.horaInicio.isNotEmpty ? _project.horaInicio : '09:00',
    );
    final endTimeCtrl = TextEditingController(
      text: _project.horaFin.isNotEmpty ? _project.horaFin : '13:00',
    );
    String cause = _project.causaType;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(settings.t('Edit Opportunity', 'Editar Voluntariado')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('Title', 'Título'),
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
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: ['Environment', 'Education', 'Community', 'Health', 'Technology']
                          .contains(cause)
                      ? cause
                      : 'Environment',
                  decoration: InputDecoration(
                    labelText: settings.t('Cause', 'Causa'),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Environment', child: Text('Environment')),
                    DropdownMenuItem(value: 'Education', child: Text('Education')),
                    DropdownMenuItem(value: 'Community', child: Text('Community')),
                    DropdownMenuItem(value: 'Health', child: Text('Health')),
                    DropdownMenuItem(value: 'Technology', child: Text('Technology')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => cause = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: vacanciesCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: settings.t('Total vacancies', 'Vacantes totales'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: districtCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('District', 'Distrito'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressCtrl,
                  decoration: InputDecoration(
                    labelText: settings.t('Address', 'Dirección'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startDateCtrl,
                        decoration: InputDecoration(
                          labelText: settings.t('Start date', 'Fecha inicio'),
                          hintText: 'YYYY-MM-DD',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: endDateCtrl,
                        decoration: InputDecoration(
                          labelText: settings.t('End date', 'Fecha fin'),
                          hintText: 'YYYY-MM-DD',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startTimeCtrl,
                        decoration: InputDecoration(
                          labelText: settings.t('Start time', 'Hora inicio'),
                          hintText: '09:00',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: endTimeCtrl,
                        decoration: InputDecoration(
                          labelText: settings.t('End time', 'Hora fin'),
                          hintText: '13:00',
                        ),
                      ),
                    ),
                  ],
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
                final vacancies = int.tryParse(vacanciesCtrl.text.trim()) ?? 10;
                Navigator.of(ctx).pop();
                await _runAction(() async {
                  final updatedDto =
                      await getIt<VolunteeringApi>().updateVolunteering(
                    convocatoriaId: _project.id,
                    title: titleCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    causeType: cause,
                    totalVacancies: vacancies < 1 ? 1 : vacancies,
                    startDate: startDateCtrl.text.trim(),
                    endDate: endDateCtrl.text.trim(),
                    startTime: startTimeCtrl.text.trim(),
                    endTime: endTimeCtrl.text.trim(),
                    addressLine: addressCtrl.text.trim(),
                    district: districtCtrl.text.trim(),
                    latitude: _project.latitude,
                    longitude: _project.longitude,
                  );
                  _project = updatedDto.toDomain();
                }, settings.t('Opportunity updated.', 'Voluntariado actualizado.'));
              },
              child: Text(settings.t('Save', 'Guardar')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rejectWithReason(
    AppSettings settings,
    ApplicationItem app,
  ) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(settings.t('Reject application', 'Rechazar postulación')),
        content: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(
            labelText: settings.t('Reason (optional)', 'Motivo (opcional)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(settings.t('Cancel', 'Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(settings.t('Reject', 'Rechazar')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _runAction(
        () => getIt<ApplicationApi>().rejectApplication(
          app.id,
          reason: reasonCtrl.text.trim(),
        ),
        settings.t('Application rejected.', 'Postulación rechazada.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isClosed = _project.status.toUpperCase() == 'CERRADA';
        final isDraft = _project.status.toUpperCase() == 'BORRADOR';

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Manage Project', 'Gestionar Proyecto'),
            showBack: true,
            actions: [
              BvRefreshAction(onRefresh: _loadAll, isLoading: _isLoading),
              const BvAppearanceActions(),
            ],
          ),
          body: SafeArea(
            child: _isLoading
                ? const Center(child: CupertinoActivityIndicator())
                : RefreshIndicator(
                    onRefresh: _loadAll,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _project.status,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${_project.availableVacancies}/${_project.totalVacantes} ${settings.t('openings', 'vacantes')}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _project.titulo,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _project.descripcion,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_project.distrito} · ${_project.ubicacion} · ${_project.fecha ?? ''}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (!isClosed)
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _isMutating
                                            ? null
                                            : () => _openEditDialog(settings),
                                        child: Text(
                                          settings.t('Edit', 'Editar'),
                                        ),
                                      ),
                                    ),
                                  if (!isClosed) const SizedBox(width: 8),
                                  if (isDraft)
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: _isMutating
                                            ? null
                                            : () => _runAction(() async {
                                                  final dto = await getIt<
                                                          VolunteeringApi>()
                                                      .publishVolunteering(
                                                          _project.id);
                                                  _project = dto.toDomain();
                                                },
                                                    settings.t(
                                                      'Opportunity published.',
                                                      'Convocatoria publicada.',
                                                    )),
                                        child: Text(
                                          settings.t('Publish', 'Publicar'),
                                        ),
                                      ),
                                    )
                                  else if (!isClosed)
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: scheme.error,
                                          side: BorderSide(color: scheme.error),
                                        ),
                                        onPressed: _isMutating
                                            ? null
                                            : () => _runAction(() async {
                                                  final dto = await getIt<
                                                          VolunteeringApi>()
                                                      .closeVolunteering(
                                                          _project.id);
                                                  _project = dto.toDomain();
                                                },
                                                    settings.t(
                                                      'Opportunity closed.',
                                                      'Convocatoria cerrada.',
                                                    )),
                                        child: Text(
                                          settings.t(
                                            'Close opportunity',
                                            'Cerrar convocatoria',
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '${settings.t('Applicants', 'Postulantes')} (${_applicants.length})',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_applicants.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Text(
                              settings.t(
                                'No applicants yet.',
                                'Aún no hay postulantes en este proyecto.',
                              ),
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          )
                        else
                          BvInsetGroup(
                            children: _applicants.map((app) {
                              final isPending =
                                  app.status.toUpperCase() == 'PENDIENTE';
                              final isAccepted =
                                  app.status.toUpperCase() == 'ACEPTADA';
                              return Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            settings.t(
                                              'Volunteer #${app.volunteerId}',
                                              'Voluntario #${app.volunteerId}',
                                            ),
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          app.status,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isAccepted
                                                ? BvColors.success
                                                : scheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${settings.t('Applied', 'Postuló')}: ${app.appliedAt}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        app.motivation.trim().isNotEmpty
                                            ? '${settings.t('Motivation', 'Motivo')}: ${app.motivation}'
                                            : settings.t(
                                                'Motivation: Not specified',
                                                'Motivo: Sin especificar',
                                              ),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    if (isPending) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: _isMutating
                                                  ? null
                                                  : () => _rejectWithReason(
                                                      settings, app),
                                              child: Text(
                                                settings.t(
                                                    'Reject', 'Rechazar'),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: _isMutating
                                                  ? null
                                                  : () => _runAction(
                                                        () => getIt<
                                                                ApplicationApi>()
                                                            .acceptApplication(
                                                                app.id),
                                                        settings.t(
                                                          'Applicant accepted.',
                                                          'Postulante aceptado.',
                                                        ),
                                                      ),
                                              child: Text(
                                                settings.t('Accept', 'Aceptar'),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ] else if (isAccepted) ...[
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: OutlinedButton.icon(
                                          onPressed: _isMutating
                                              ? null
                                              : () => _runAction(
                                                    () => getIt<
                                                            CertificateApi>()
                                                        .issueCertificate(
                                                      volunteerId:
                                                          app.volunteerId,
                                                      convocatoriaId:
                                                          _project.id,
                                                      accreditedHours: 4,
                                                    ),
                                                    settings.t(
                                                      'Certificate issued.',
                                                      'Certificado emitido.',
                                                    ),
                                                  ),
                                          icon: const Icon(
                                            CupertinoIcons.checkmark_seal,
                                            size: 16,
                                          ),
                                          label: Text(
                                            settings.t(
                                              'Issue Certificate (4h)',
                                              'Emitir Certificado (4h)',
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 18),
                        Text(
                          settings.t(
                            'Field Activity & Attendance',
                            'Actividad de Campo y Asistencia',
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_activity == null)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Text(
                              settings.t(
                                'Activity could not be initialized.',
                                'No se pudo inicializar la actividad.',
                              ),
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _activity!.titulo,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _activity!.status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (_activity!.status == 'PLANIFICADA')
                                  FilledButton(
                                    onPressed: _isMutating
                                        ? null
                                        : () => _runAction(
                                              () => getIt<
                                                      OrganizationActivityApi>()
                                                  .startActivity(_activity!.id),
                                              settings.t(
                                                'Activity started.',
                                                'Actividad iniciada.',
                                              ),
                                            ),
                                    child: Text(
                                      settings.t(
                                        'Start Activity',
                                        'Iniciar Actividad',
                                      ),
                                    ),
                                  )
                                else if (_activity!.status == 'EN_CURSO')
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: BvColors.orange,
                                    ),
                                    onPressed: _isMutating
                                        ? null
                                        : () => _runAction(
                                              () => getIt<
                                                      OrganizationActivityApi>()
                                                  .completeActivity(
                                                      _activity!.id),
                                              settings.t(
                                                'Activity completed and hours accredited.',
                                                'Actividad finalizada y horas acreditadas.',
                                              ),
                                            ),
                                    child: Text(
                                      settings.t(
                                        'Complete & Accredit Hours',
                                        'Finalizar y Acreditar Horas',
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                if (_attendanceDraft.isEmpty)
                                  Text(
                                    settings.t(
                                      'Accept applicants to take field attendance.',
                                      'Acepta postulantes para registrar asistencia.',
                                    ),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  )
                                else ...[
                                  for (var i = 0;
                                      i < _attendanceDraft.length;
                                      i++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${settings.t('Volunteer', 'Voluntario')} #${_attendanceDraft[i].volunteerId} (${_attendanceDraft[i].certifiedHours}h)',
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                          CupertinoSwitch(
                                            value:
                                                _attendanceDraft[i].isPresent,
                                            onChanged: _activity!.status ==
                                                    'COMPLETADA'
                                                ? null
                                                : (val) {
                                                    setState(() {
                                                      _attendanceDraft[i] =
                                                          _attendanceDraft[i]
                                                              .copyWith(
                                                        isPresent: val,
                                                        certifiedHours: val &&
                                                                _attendanceDraft[
                                                                            i]
                                                                        .certifiedHours ==
                                                                    0
                                                            ? 4
                                                            : _attendanceDraft[
                                                                    i]
                                                                .certifiedHours,
                                                      );
                                                    });
                                                  },
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (_activity!.status != 'COMPLETADA')
                                    OutlinedButton(
                                      onPressed: _isMutating
                                          ? null
                                          : () => _runAction(
                                                () => getIt<
                                                        OrganizationActivityApi>()
                                                    .recordBulkAttendance(
                                                  _activity!.id,
                                                  _attendanceDraft,
                                                ),
                                                settings.t(
                                                  'Attendance saved.',
                                                  'Asistencia guardada.',
                                                ),
                                              ),
                                      child: Text(
                                        settings.t(
                                          'Save Attendance',
                                          'Guardar Asistencia',
                                        ),
                                      ),
                                    ),
                                ],
                              ],
                            ),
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
