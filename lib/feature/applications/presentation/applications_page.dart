import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/applications/domain/application_item.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/volunteering/infrastructure/organization_activity_api.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  String _selectedTab = 'PENDIENTE';
  bool _isLoading = true;
  String? _errorMessage;
  List<ApplicationItem> _items = [];
  Map<int, OrganizationActivity?> _activitiesByConvocatoria = {};
  int? _checkingInConvocatoriaId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = getIt<SessionManager>().current;
    if (session == null || session.isOrganization || session.volunteerId == null) {
      if (!mounted) return;
      setState(() {
        _items = [];
        _activitiesByConvocatoria = {};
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
      final items = await getIt<ApplicationApi>().getVolunteerApplications(
        session.volunteerId!,
      );
      final activityMap = <int, OrganizationActivity?>{};
      for (final app in items) {
        if (app.status.toUpperCase().contains('ACEPTADA')) {
          try {
            activityMap[app.convocatoriaId] =
                await getIt<OrganizationActivityApi>()
                    .getByConvocatoria(app.convocatoriaId);
          } catch (_) {}
        }
      }
      if (!mounted) return;
      setState(() {
        _items = items;
        _activitiesByConvocatoria = activityMap;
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

  Future<void> _markMyAttendance(
    AppSettings settings,
    ApplicationItem item,
    OrganizationActivity activity,
  ) async {
    final volunteerId = getIt<SessionManager>().current?.volunteerId;
    if (volunteerId == null) return;

    setState(() => _checkingInConvocatoriaId = item.convocatoriaId);
    try {
      final existingEntry = activity.asistencias
          .where((a) => a.volunteerId == volunteerId)
          .firstOrNull;
      final updated = await getIt<OrganizationActivityApi>()
          .recordBulkAttendance(
        activity.id,
        [
          AttendanceEntry(
            id: existingEntry?.id ?? 0,
            actividadId: activity.id,
            postulacionId: item.id,
            volunteerId: volunteerId,
            isPresent: true,
            certifiedHours: existingEntry?.certifiedHours != null &&
                    existingEntry!.certifiedHours > 0
                ? existingEntry.certifiedHours
                : 4,
            supervisorNotes: existingEntry?.supervisorNotes ??
                'Student self check-in',
          ),
        ],
      );
      if (!mounted) return;
      setState(() {
        _activitiesByConvocatoria[item.convocatoriaId] = updated;
        _checkingInConvocatoriaId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settings.t(
              'Attendance marked successfully.',
              'Tu asistencia fue registrada correctamente.',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _checkingInConvocatoriaId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _cancel(ApplicationItem item) async {
    try {
      await getIt<ApplicationApi>().cancelApplication(item.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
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
        final filtered = _items
            .where((e) => e.status.toUpperCase().contains(_selectedTab))
            .toList();

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('My Applications', 'Mis Postulaciones'),
            actions: [
              BvRefreshAction(onRefresh: _load, isLoading: _isLoading),
              const BvAppearanceActions(),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: scheme.surface,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: CupertinoSlidingSegmentedControl<String>(
                    groupValue: _selectedTab,
                    children: {
                      'PENDIENTE': Text(
                        settings.t('Pending', 'Pendientes'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      'ACEPTADA': Text(
                        settings.t('Accepted', 'Aceptadas'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      'CANCELADA': Text(
                        settings.t('Cancelled', 'Canceladas'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    },
                    onValueChanged: (value) {
                      if (value != null) setState(() => _selectedTab = value);
                    },
                  ),
                ),
                Divider(height: 0.5, thickness: 0.5, color: scheme.outlineVariant),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CupertinoActivityIndicator())
                      : _errorMessage != null && filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: scheme.error),
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: _load,
                                      child: Text(
                                        settings.t('Retry', 'Reintentar'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    settings.t(
                                      'No applications in this status.',
                                      'No tienes postulaciones en este estado.',
                                    ),
                                    style: TextStyle(color: scheme.onSurfaceVariant),
                                  ),
                                )
                              : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                                  BvInsetGroup(
                                    children: filtered.map((item) {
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
                                                    item.convocatoriaTitle,
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                      color: scheme.onSurface,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  item.status,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: scheme.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${item.organizationName} · ${item.appliedAt}',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                            if (item.motivation.trim().isNotEmpty) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                '${settings.t('Motivation', 'Motivo')}: ${item.motivation}',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                            if (_selectedTab == 'ACEPTADA') ...[
                                              const SizedBox(height: 10),
                                              Builder(
                                                builder: (_) {
                                                  final activity =
                                                      _activitiesByConvocatoria[
                                                          item.convocatoriaId];
                                                  final volunteerId =
                                                      getIt<SessionManager>()
                                                          .current
                                                          ?.volunteerId;
                                                  final myEntry = activity
                                                      ?.asistencias
                                                      .where((a) =>
                                                          a.volunteerId ==
                                                          volunteerId)
                                                      .firstOrNull;
                                                  final isPresent =
                                                      myEntry?.isPresent ??
                                                          false;
                                                  final isInProgress =
                                                      activity?.status ==
                                                          'EN_CURSO';

                                                  if (activity == null) {
                                                    return Text(
                                                      settings.t(
                                                        'Activity pending initialization by NGO.',
                                                        'Actividad pendiente de inicio por la ONG.',
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    );
                                                  }
                                                  if (isPresent) {
                                                    return Text(
                                                      settings.t(
                                                        'Attendance confirmed (${myEntry?.certifiedHours ?? 4}h)',
                                                        'Asistencia confirmada (${myEntry?.certifiedHours ?? 4}h)',
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: BvColors.success,
                                                      ),
                                                    );
                                                  }
                                                  if (!isInProgress) {
                                                    return Text(
                                                      settings.t(
                                                        'Activity status: ${activity.status}. Waiting for NGO to start.',
                                                        'Estado de actividad: ${activity.status}. Esperando inicio de la ONG.',
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    );
                                                  }
                                                  final isBusy =
                                                      _checkingInConvocatoriaId ==
                                                          item.convocatoriaId;
                                                  return FilledButton(
                                                    onPressed: isBusy
                                                        ? null
                                                        : () =>
                                                            _markMyAttendance(
                                                              settings,
                                                              item,
                                                              activity,
                                                            ),
                                                    child: isBusy
                                                        ? const CupertinoActivityIndicator(
                                                            color:
                                                                BvColors.white,
                                                          )
                                                        : Text(
                                                            settings.t(
                                                              'Mark My Attendance',
                                                              'Marcar mi asistencia',
                                                            ),
                                                          ),
                                                  );
                                                },
                                              ),
                                            ],
                                            if (_selectedTab == 'PENDIENTE') ...[
                                              const SizedBox(height: 8),
                                              Align(
                                                alignment: Alignment.centerRight,
                                                child: CupertinoButton(
                                                  padding: EdgeInsets.zero,
                                                  minSize: 28,
                                                  onPressed: () => _cancel(item),
                                                  child: Text(
                                                    settings.t(
                                                      'Cancel application',
                                                      'Cancelar postulación',
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: scheme.error,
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
                                ],
                              ),
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
