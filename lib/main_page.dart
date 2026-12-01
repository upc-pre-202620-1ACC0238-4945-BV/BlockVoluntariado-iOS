import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/feature/applications/presentation/applications_page.dart';
import 'package:block_voluntariado/feature/certificates/presentation/certificates_page.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_page.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/profile/presentation/profile_page.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/volunteering_page.dart';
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
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    setupDependencies();
    _discoveryViewModel = getIt<DiscoveryViewModel>();
    _pages = [
      DiscoveryPage(viewModel: _discoveryViewModel),
      const ApplicationsPage(),
      VolunteeringPage(
        onOpportunityPublished: () {
          _discoveryViewModel.loadVolunteering();
          if (mounted) {
            setState(() => _selectedIndex = 0);
          }
        },
      ),
      const CertificatesPage(),
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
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
              onTap: (idx) => setState(() => _selectedIndex = idx),
              items: [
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
                  icon: const Icon(CupertinoIcons.plus_circle),
                  activeIcon: const Icon(CupertinoIcons.plus_circle_fill),
                  label: settings.t('Publish', 'Publicar'),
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
              ],
            ),
          ),
        );
      },
    );
  }
}
