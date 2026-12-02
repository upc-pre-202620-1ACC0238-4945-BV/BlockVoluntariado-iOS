import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_api.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/project_management_page.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/volunteering_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MyProjectsPage extends StatefulWidget {
  final VoidCallback? onProjectsMutated;

  const MyProjectsPage({super.key, this.onProjectsMutated});

  @override
  State<MyProjectsPage> createState() => _MyProjectsPageState();
}

class _MyProjectsPageState extends State<MyProjectsPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Volunteering> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final orgId = getIt<SessionManager>().current?.userId ?? 0;
    if (orgId <= 0) {
      setState(() {
        _projects = [];
        _isLoading = false;
      });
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

  Future<void> _openCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteeringPage(
          onOpportunityPublished: () {
            Navigator.of(context).pop();
            widget.onProjectsMutated?.call();
            _loadProjects();
          },
        ),
      ),
    );
    await _loadProjects();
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
            title: settings.t('My Projects', 'Mis Proyectos'),
            actions: [
              const BvNotificationBellAction(),
              BvRefreshAction(onRefresh: _loadProjects, isLoading: _isLoading),
              CupertinoButton(
                padding: const EdgeInsets.only(right: 12),
                minSize: 32,
                onPressed: _openCreate,
                child: Icon(
                  CupertinoIcons.plus_circle_fill,
                  size: 22,
                  color: BvColors.orange,
                ),
              ),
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
                                onPressed: _loadProjects,
                                child: Text(settings.t('Retry', 'Reintentar')),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProjects,
                        child: _projects.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  const SizedBox(height: 60),
                                  Text(
                                    settings.t(
                                      'You have not created any projects yet.',
                                      'Aún no has creado proyectos de voluntariado.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: BvColors.orange,
                                    ),
                                    onPressed: _openCreate,
                                    child: Text(
                                      settings.t(
                                        'Create Opportunity',
                                        'Crear Voluntariado',
                                      ),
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
                                            onChanged: () {
                                              widget.onProjectsMutated?.call();
                                            },
                                          ),
                                        ),
                                      );
                                      await _loadProjects();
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
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      scheme.primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  item.status,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: scheme
                                                        .onPrimaryContainer,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                item.causaType,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                              const Spacer(),
                                              Icon(
                                                CupertinoIcons.chevron_forward,
                                                size: 16,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item.titulo,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${item.distrito} · ${item.availableVacancies}/${item.totalVacantes} ${settings.t('spots left', 'vacantes')}',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: scheme.onSurfaceVariant,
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
