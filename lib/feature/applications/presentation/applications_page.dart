import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/applications/domain/application_item.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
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
  List<ApplicationItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final volunteerId = getIt<SessionManager>().current?.volunteerId ?? 1;
    final items = await getIt<ApplicationApi>().getVolunteerApplications(volunteerId);
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  Future<void> _cancel(ApplicationItem item) async {
    await getIt<ApplicationApi>().cancelApplication(item.id);
    await _load();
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
            actions: const [BvAppearanceActions()],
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
