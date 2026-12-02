import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_store.dart';
import 'package:block_voluntariado/feature/notifications/presentation/notifications_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Standard iOS inline navigation bar with chevron `<` back action,
/// centered title, and optional right actions separated by a 0.5px hairline divider.
class BvIosHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;

  const BvIosHeader({
    super.key,
    required this.title,
    this.showBack = false,
    this.onBack,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canPop = showBack || Navigator.of(context).canPop();

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 0.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: canPop
                    ? CupertinoButton(
                        padding: const EdgeInsets.only(left: 8),
                        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.chevron_back,
                              size: 20,
                              color: scheme.primary,
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 56),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Monochrome iOS header refresh button.
class BvRefreshAction extends StatelessWidget {
  final VoidCallback onRefresh;
  final bool isLoading;

  const BvRefreshAction({
    super.key,
    required this.onRefresh,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: settings.t('Refresh', 'Actualizar'),
      button: true,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minSize: 32,
        onPressed: isLoading ? null : onRefresh,
        child: isLoading
            ? const CupertinoActivityIndicator(radius: 8)
            : Icon(
                CupertinoIcons.refresh,
                size: 18,
                color: scheme.primary,
              ),
      ),
    );
  }
}

/// Monochrome iOS header bell icon with unread badge.
class BvNotificationBellAction extends StatelessWidget {
  const BvNotificationBellAction({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<NotificationStore>()) {
      return const SizedBox.shrink();
    }
    final settings = getIt<AppSettings>();
    final store = getIt<NotificationStore>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final unread = store.unreadCount;
        return Semantics(
          label: settings.t('Notifications', 'Notificaciones'),
          button: true,
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minSize: 32,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  CupertinoIcons.bell,
                  size: 18,
                  color: scheme.primary,
                ),
                if (unread > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(minWidth: 14),
                      child: Text(
                        unread > 99 ? '99+' : '$unread',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.onError,
                        ),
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

/// Monochrome iOS header controls for dark mode and en_US / es_419 switching.
class BvAppearanceActions extends StatelessWidget {
  const BvAppearanceActions({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BvNotificationBellAction(),
            Semantics(
              label: settings.t('Toggle appearance', 'Cambiar apariencia'),
              button: true,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minSize: 32,
                onPressed: settings.toggleDarkMode,
                child: Icon(
                  settings.isDarkMode
                      ? CupertinoIcons.sun_max
                      : CupertinoIcons.moon,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
            ),
            Semantics(
              label: settings.t('Switch language to Spanish', 'Cambiar idioma a inglés'),
              button: true,
              child: CupertinoButton(
                padding: const EdgeInsets.only(left: 2, right: 12),
                minSize: 32,
                onPressed: settings.toggleLanguage,
                child: Text(
                  settings.isSpanish ? 'EN' : 'ES',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Flat iOS InsetGrouped container with 1px subtle border and 0.5px dividers.
class BvInsetGroup extends StatelessWidget {
  final List<Widget> children;

  const BvInsetGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant, width: 1),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 0.5,
                thickness: 0.5,
                indent: 16,
                color: scheme.outlineVariant,
              ),
          ],
        ],
      ),
    );
  }
}
