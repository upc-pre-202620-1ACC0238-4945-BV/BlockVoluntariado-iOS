import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_store.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    setupDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getIt<NotificationStore>().refresh();
      }
    });
  }

  void _openPreferencesSheet(AppSettings settings, NotificationStore store) {
    final current = store.preferences;
    bool email = current?.emailEnabled ?? true;
    bool push = current?.pushEnabled ?? true;
    bool causeAlerts = current?.causeAlerts ?? true;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            settings.t('Notification Preferences', 'Preferencias de Notificación'),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(settings.t('Push alerts', 'Alertas push')),
                value: push,
                onChanged: (v) => setDialogState(() => push = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(settings.t('Email alerts', 'Alertas por correo')),
                value: email,
                onChanged: (v) => setDialogState(() => email = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(settings.t('Cause match alerts', 'Alertas por causas')),
                value: causeAlerts,
                onChanged: (v) => setDialogState(() => causeAlerts = v),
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
                Navigator.of(ctx).pop();
                await store.updatePreferences(
                  emailEnabled: email,
                  pushEnabled: push,
                  causeAlerts: causeAlerts,
                );
              },
              child: Text(settings.t('Save', 'Guardar')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final store = getIt<NotificationStore>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([settings, store]),
      builder: (context, _) {
        final visible = _unreadOnly
            ? store.items.where((e) => !e.isRead).toList()
            : store.items;

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Notifications', 'Notificaciones'),
            showBack: true,
            actions: [
              BvRefreshAction(
                onRefresh: () => store.refresh(),
                isLoading: store.isLoading,
              ),
              CupertinoButton(
                padding: const EdgeInsets.only(right: 10),
                minSize: 32,
                onPressed: () => _openPreferencesSheet(settings, store),
                child: Icon(
                  CupertinoIcons.slider_horizontal_3,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoSlidingSegmentedControl<bool>(
                          groupValue: _unreadOnly,
                          children: {
                            false: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 6,
                              ),
                              child: Text(
                                '${settings.t('All', 'Todas')} (${store.items.length})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                            true: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 6,
                              ),
                              child: Text(
                                '${settings.t('Unread', 'No leídas')} (${store.unreadCount})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                          },
                          onValueChanged: (val) {
                            if (val != null) setState(() => _unreadOnly = val);
                          },
                        ),
                      ),
                      if (store.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: store.markAllRead,
                          child: Text(
                            settings.t('Mark all', 'Leer todas'),
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Divider(height: 0.5, thickness: 0.5, color: scheme.outlineVariant),
                Expanded(
                  child: store.isLoading && store.items.isEmpty
                      ? const Center(child: CupertinoActivityIndicator())
                      : visible.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  settings.t(
                                    'No notifications in this view.',
                                    'No tienes notificaciones en esta vista.',
                                  ),
                                  style: TextStyle(color: scheme.onSurfaceVariant),
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () => store.refresh(),
                              child: ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                                  BvInsetGroup(
                                    children: visible.map((notif) {
                                      return InkWell(
                                        onTap: notif.isRead
                                            ? null
                                            : () => store.markRead(notif.id),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 8,
                                                height: 8,
                                                margin: const EdgeInsets.only(
                                                  top: 6,
                                                  right: 10,
                                                ),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: notif.isRead
                                                      ? Colors.transparent
                                                      : scheme.primary,
                                                ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            notif.title,
                                                            style: TextStyle(
                                                              fontSize: 14.5,
                                                              fontWeight:
                                                                  notif.isRead
                                                                      ? FontWeight
                                                                          .w500
                                                                      : FontWeight
                                                                          .w700,
                                                            ),
                                                          ),
                                                        ),
                                                        Text(
                                                          notif.type,
                                                          style: TextStyle(
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                scheme.primary,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      notif.message,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                    if (notif.sentAt
                                                        .isNotEmpty) ...[
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        notif.sentAt,
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: scheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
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
