import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/project_management_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrganizationActivitiesPage extends StatefulWidget {
  final VoidCallback? onProjectsMutated;

  const OrganizationActivitiesPage({super.key, this.onProjectsMutated});

  @override
  State<OrganizationActivitiesPage> createState() =>
      _OrganizationActivitiesPageState();
}

class _OrganizationActivitiesPageState
    extends State<OrganizationActivitiesPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Volunteering> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final orgId = getIt<SessionManager>().current?.userId ?? 0;
    if (orgId <= 0) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final dtos =
          await getIt<VolunteeringApi>().getOrganizationVolunteering(orgId);
      if (!mounted) return;
      setState(() {
        _projects = dtos.map((e) => e.toDomain()).toList();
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

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Field Activities', 'Actividades'),
            actions: [
              BvRefreshAction(onRefresh: _load, isLoading: _isLoading),
              const BvAppearanceActions(),
            ],
          ),
          body: SafeArea(
            child: _isLoading
                ? const Center(child: CupertinoActivityIndicator())
                : _errorMessage != null && _projects.isEmpty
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
                                child: Text(settings.t('Retry', 'Reintentar')),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: _projects.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  const SizedBox(height: 60),
                                  Text(
                                    settings.t(
                                      'Create a project first to manage field attendance.',
                                      'Crea un proyecto para gestionar actividades y asistencia.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: _projects.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) {
                                  final item = _projects[index];
                                  return GestureDetector(
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ProjectManagementPage(
                                            project: item,
                                            onChanged: widget.onProjectsMutated,
                                          ),
                                        ),
                                      );
                                      await _load();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: scheme.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: scheme.outlineVariant,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.titulo,
                                                  style: const TextStyle(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${item.fecha ?? ''} · ${item.distrito}',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            settings.t(
                                              'Attendance',
                                              'Asistencia',
                                            ),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: scheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
          ),
        );
      },
    );
  }
}
