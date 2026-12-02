import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/applications/presentation/applications_page.dart';
import 'package:block_voluntariado/feature/certificates/presentation/certificates_page.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_page.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_store.dart';
import 'package:block_voluntariado/feature/profile/presentation/profile_page.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/my_projects_page.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/organization_activities_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Mainpage extends StatefulWidget {
  const Mainpage({super.key});

  @override
  State<Mainpage> createState() => _MainpageState();
}

class _MainpageState extends State<Mainpage> {
  int _selectedIndex = 0;
  late final DiscoveryViewModel _discoveryViewModel;
  late final bool _isOrganization;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    setupDependencies();
    _discoveryViewModel = getIt<DiscoveryViewModel>();
    _isOrganization = getIt<SessionManager>().current?.isOrganization ?? false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getIt<NotificationStore>().startPolling();
      }
    });

    _pages = _isOrganization
        ? [
            DiscoveryPage(viewModel: _discoveryViewModel),
            MyProjectsPage(
              onProjectsMutated: () => _discoveryViewModel.loadVolunteering(),
            ),
            OrganizationActivitiesPage(
              onProjectsMutated: () => _discoveryViewModel.loadVolunteering(),
            ),
            const CertificatesPage(),
            const ProfilePage(),
          ]
        : [
            DiscoveryPage(viewModel: _discoveryViewModel),
            const ApplicationsPage(),
            const CertificatesPage(),
            const ProfilePage(),
          ];
  }

  @override
  void dispose() {
    if (getIt.isRegistered<NotificationStore>()) {
      getIt<NotificationStore>().stopPolling();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final items = _isOrganization
            ? [
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.compass),
                  activeIcon: const Icon(CupertinoIcons.compass_fill),
                  label: settings.t('Explore', 'Explorar'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.folder),
                  activeIcon: const Icon(CupertinoIcons.folder_fill),
                  label: settings.t('My Projects', 'Mis Proyectos'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.calendar_today),
                  activeIcon: const Icon(CupertinoIcons.calendar),
                  label: settings.t('Activities', 'Actividades'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.checkmark_seal),
                  activeIcon: const Icon(CupertinoIcons.checkmark_seal_fill),
                  label: settings.t('Verify', 'Verificar'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.person_circle),
                  activeIcon: const Icon(CupertinoIcons.person_circle_fill),
                  label: settings.t('Profile', 'Perfil'),
                ),
              ]
            : [
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.compass),
                  activeIcon: const Icon(CupertinoIcons.compass_fill),
                  label: settings.t('Explore', 'Explorar'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.doc_text),
                  activeIcon: const Icon(CupertinoIcons.doc_text_fill),
                  label: settings.t('Applied', 'Postulaciones'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.checkmark_seal),
                  activeIcon: const Icon(CupertinoIcons.checkmark_seal_fill),
                  label: settings.t('Verify', 'Certificados'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.person_circle),
                  activeIcon: const Icon(CupertinoIcons.person_circle_fill),
                  label: settings.t('Profile', 'Perfil'),
                ),
              ];

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: scheme.outlineVariant, width: 0.5),
              ),
            ),
            child: CupertinoTabBar(
              currentIndex: _selectedIndex,
              backgroundColor: scheme.surface,
              activeColor: scheme.primary,
              inactiveColor: scheme.onSurfaceVariant,
              border: null,
              onTap: (idx) {
                setState(() => _selectedIndex = idx);
                if (idx == 0) {
                  _discoveryViewModel.loadVolunteering();
                }
                getIt<NotificationStore>().refresh(silent: true);
              },
              items: items,
            ),
          ),
        );
      },
    );
  }
}
