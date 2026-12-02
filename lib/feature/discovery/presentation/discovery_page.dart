import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/applications/infrastructure/application_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/evaluacion_api.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/profile/domain/organization_profile.dart';
import 'package:block_voluntariado/feature/profile/infrastructure/profile_api.dart';
import 'package:block_voluntariado/feature/volunteering/infrastructure/organization_activity_api.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DiscoveryPage extends StatefulWidget {
  final DiscoveryViewModel viewModel;

  const DiscoveryPage({super.key, required this.viewModel});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  static const _filters = [
    'All',
    'Near me',
    'Saved',
    'Environment',
    'Education',
    'Community',
  ];

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadVolunteering();
  }

  List<Volunteering> _applyFilters(List<Volunteering> source) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = source.where((item) {
      final matchesQuery = query.isEmpty ||
          item.titulo.toLowerCase().contains(query) ||
          item.ubicacion.toLowerCase().contains(query) ||
          item.distrito.toLowerCase().contains(query) ||
          item.causaType.toLowerCase().contains(query);
      if (!matchesQuery) return false;

      if (_selectedFilter == 'Saved') {
        return widget.viewModel.favoriteIds.contains(item.id);
      }
      if (_selectedFilter == 'Environment') {
        return item.causaType.toLowerCase().contains('env') ||
            item.causaType.toLowerCase().contains('medio') ||
            item.titulo.toLowerCase().contains('reforest') ||
            item.titulo.toLowerCase().contains('beach');
      }
      if (_selectedFilter == 'Education') {
        return item.causaType.toLowerCase().contains('edu') ||
            item.titulo.toLowerCase().contains('tutor');
      }
      if (_selectedFilter == 'Community') {
        return item.causaType.toLowerCase().contains('comm') ||
            item.causaType.toLowerCase().contains('comun') ||
            item.causaType.toLowerCase().contains('social');
      }
      return true;
    }).toList();

    if (_selectedFilter == 'Near me') {
      filtered.sort((a, b) {
        final dA = widget.viewModel.distanceKmFor(a) ?? 9999;
        final dB = widget.viewModel.distanceKmFor(b) ?? 9999;
        return dA.compareTo(dB);
      });
    }
    return filtered;
  }

  String _filterLabel(AppSettings settings, String key) {
    switch (key) {
      case 'Near me':
        return settings.t('Near me', 'Cerca de mí');
      case 'Saved':
        return settings.t('Saved', 'Guardadas');
      case 'Environment':
        return settings.t('Environment', 'Medio ambiente');
      case 'Education':
        return settings.t('Education', 'Educación');
      case 'Community':
        return settings.t('Community', 'Comunidad');
      default:
        return settings.t('All', 'Todas');
    }
  }

  void _openDetailsModal(BuildContext context, Volunteering item) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;
    final session = getIt<SessionManager>().current;
    final isOrganization = session?.isOrganization ?? false;
    final motivationController = TextEditingController();
    final distanceKm = widget.viewModel.distanceKmFor(item);
    bool isSubmitting = false;
    String? modalError;
    String? appliedStatus = widget.viewModel.appliedStatuses[item.id];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item.titulo,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.causaType} - ${item.distrito}'
                        '${distanceKm != null ? ' (${distanceKm.toStringAsFixed(1)} km)' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (item.latitude != null && item.longitude != null)
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.network(
                            ApiConfig.osmStaticMapUrl(
                              latitude: item.latitude!,
                              longitude: item.longitude!,
                            ),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: scheme.surfaceContainerLow,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.map_pin_ellipse,
                                    color: scheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'OpenStreetMap: ${item.ubicacion} '
                                      '(${item.latitude!.toStringAsFixed(4)}, '
                                      '${item.longitude!.toStringAsFixed(4)})',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        item.descripcion,
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurface,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BvInsetGroup(
                        children: [
                          _DetailRow(
                            icon: CupertinoIcons.location,
                            label: item.ubicacion,
                          ),
                          _DetailRow(
                            icon: CupertinoIcons.calendar,
                            label: '${item.fecha ?? '2026-11-20'} · ${item.horaInicio}-${item.horaFin}',
                          ),
                          _DetailRow(
                            icon: CupertinoIcons.person_2,
                            label: settings.t(
                              '${item.availableVacancies} openings left',
                              '${item.availableVacancies} vacantes disponibles',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _HostOrganizationAndRatingsSection(
                        convocatoriaId: item.id,
                        organizationId: item.organizationId,
                        currentUserId: session?.userId,
                        isOrganization: isOrganization,
                        settings: settings,
                      ),
                      const SizedBox(height: 14),
                      if (isOrganization)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.info_circle,
                                size: 17,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  settings.t(
                                    'Organization view: read-only details. Manage your own opportunities in My Projects.',
                                    'Vista de organización: solo lectura. Gestiona tus voluntariados en Mis Proyectos.',
                                  ),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (appliedStatus != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.primary, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.checkmark_circle_fill,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  settings.t(
                                    'You already applied to this opportunity ($appliedStatus).',
                                    'Ya estás postulado a este voluntariado ($appliedStatus).',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        TextField(
                          controller: motivationController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: settings.t(
                              'Motivation (optional)',
                              'Motivación (opcional)',
                            ),
                          ),
                        ),
                        if (modalError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            modalError!,
                            style: TextStyle(fontSize: 12.5, color: scheme.error),
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: BvColors.orange,
                            foregroundColor: BvColors.white,
                          ),
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  setModalState(() {
                                    isSubmitting = true;
                                    modalError = null;
                                  });
                                  try {
                                    final created =
                                        await getIt<ApplicationApi>().apply(
                                      convocatoriaId: item.id,
                                      convocatoriaTitle: item.titulo,
                                      motivation:
                                          motivationController.text.trim(),
                                    );
                                    widget.viewModel.markApplied(
                                      item.id,
                                      created.status,
                                    );
                                    widget.viewModel.loadVolunteering();
                                    if (!ctx.mounted) return;
                                    Navigator.of(ctx).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          settings.t(
                                            'Application submitted successfully.',
                                            'Postulación registrada correctamente.',
                                          ),
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    final raw = e
                                        .toString()
                                        .replaceFirst('Exception: ', '');
                                    final isConflict = raw.contains('409') ||
                                        raw.toLowerCase().contains('ya cuenta') ||
                                        raw.toLowerCase().contains('conflict');
                                    if (isConflict) {
                                      widget.viewModel.markApplied(
                                        item.id,
                                        'PENDIENTE',
                                      );
                                    }
                                    if (!ctx.mounted) return;
                                    setModalState(() {
                                      isSubmitting = false;
                                      if (isConflict) {
                                        appliedStatus = 'PENDIENTE';
                                      } else {
                                        modalError = raw.isNotEmpty
                                            ? raw
                                            : settings.t(
                                                'Could not submit application.',
                                                'No se pudo registrar la postulación.',
                                              );
                                      }
                                    });
                                  }
                                },
                          child: isSubmitting
                              ? const CupertinoActivityIndicator(
                                  color: BvColors.white,
                                )
                              : Text(
                                  settings.t(
                                    'Apply for Volunteering',
                                    'Postular a Voluntariado',
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([settings, widget.viewModel]),
      builder: (context, _) {
        final items = _applyFilters(widget.viewModel.volunteering);

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Explore', 'Explorar'),
            actions: [
              BvRefreshAction(
                onRefresh: widget.viewModel.loadVolunteering,
                isLoading: widget.viewModel.isLoading,
              ),
              const BvAppearanceActions(),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  color: scheme.surface,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Column(
                    children: [
                      CupertinoSearchTextField(
                        placeholder: settings.t(
                          'Search cause, NGO or district',
                          'Buscar causa, ONG o distrito',
                        ),
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 34,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, index) {
                            final key = _filters[index];
                            final selected = _selectedFilter == key;
                            return ChoiceChip(
                              label: Text(_filterLabel(settings, key)),
                              selected: selected,
                              elevation: 0,
                              pressElevation: 0,
                              showCheckmark: false,
                              side: BorderSide(
                                color: selected
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              onSelected: (_) {
                                setState(() => _selectedFilter = key);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 0.5, thickness: 0.5, color: scheme.outlineVariant),
                Expanded(
                  child: widget.viewModel.isLoading
                      ? const Center(child: CupertinoActivityIndicator())
                      : items.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.viewModel.errorMessage ??
                                          settings.t(
                                            'No volunteer opportunities found.',
                                            'No se encontraron convocatorias.',
                                          ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: widget.viewModel.errorMessage !=
                                                null
                                            ? scheme.error
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed:
                                          widget.viewModel.loadVolunteering,
                                      child: Text(
                                        settings.t('Retry', 'Reintentar'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: widget.viewModel.loadVolunteering,
                              child: ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) {
                                  final item = items[index];
                                  final saved = widget.viewModel.favoriteIds
                                      .contains(item.id);
                                  final distKm =
                                      widget.viewModel.distanceKmFor(item);
                                  return _VolunteeringFlatCard(
                                    item: item,
                                    isSaved: saved,
                                    distanceKm: distKm,
                                    onToggleSave: () =>
                                        widget.viewModel.toggleFavorite(item.id),
                                    onTap: () =>
                                        _openDetailsModal(context, item),
                                  );
                                },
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

class _VolunteeringFlatCard extends StatelessWidget {
  final Volunteering item;
  final bool isSaved;
  final double? distanceKm;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  const _VolunteeringFlatCard({
    required this.item,
    required this.isSaved,
    required this.distanceKm,
    required this.onToggleSave,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant, width: 1),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.causaType,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                if (distanceKm != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${distanceKm!.toStringAsFixed(1)} km',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  onPressed: onToggleSave,
                  icon: Icon(
                    isSaved ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                    size: 19,
                    color: isSaved ? BvColors.orange : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.titulo,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.descripcion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Divider(height: 0.5, thickness: 0.5, color: scheme.outlineVariant),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  CupertinoIcons.location,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.distrito} - ${item.ubicacion}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  settings.t(
                    '${item.availableVacancies} spots',
                    '${item.availableVacancies} vacantes',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _HostOrganizationAndRatingsSection extends StatefulWidget {
  final int convocatoriaId;
  final int organizationId;
  final int? currentUserId;
  final bool isOrganization;
  final AppSettings settings;

  const _HostOrganizationAndRatingsSection({
    required this.convocatoriaId,
    required this.organizationId,
    required this.currentUserId,
    required this.isOrganization,
    required this.settings,
  });

  @override
  State<_HostOrganizationAndRatingsSection> createState() =>
      _HostOrganizationAndRatingsSectionState();
}

class _HostOrganizationAndRatingsSectionState
    extends State<_HostOrganizationAndRatingsSection> {
  bool _loading = true;
  OrganizationProfile? _orgProfile;
  List<ReviewItem> _orgReviews = const [];
  List<ParticipantRatingSummary> _participants = const [];
  bool _canRateParticipants = false;

  bool get _isOwnProject =>
      widget.currentUserId != null &&
      widget.currentUserId == widget.organizationId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    OrganizationProfile? profile;
    List<ReviewItem> orgReviews = const [];
    List<ParticipantRatingSummary> participants = const [];
    bool canRate = false;

    try {
      profile = await getIt<ProfileApi>()
          .getOrganizationProfileByUserId(widget.organizationId);
    } catch (_) {}

    if (!widget.isOrganization || _isOwnProject) {
      try {
        orgReviews = await getIt<EvaluacionApi>()
            .getReviewsByTarget(widget.organizationId);
      } catch (_) {}
    }

    if (widget.isOrganization && _isOwnProject) {
      try {
        participants = await getIt<EvaluacionApi>()
            .getParticipantRatingsByConvocatoria(widget.convocatoriaId);
      } catch (_) {}

      try {
        final activity = await getIt<OrganizationActivityApi>()
            .getByConvocatoria(widget.convocatoriaId);
        canRate = activity?.status == 'COMPLETADA';
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _orgProfile = profile;
      _orgReviews = orgReviews;
      _participants = participants;
      _canRateParticipants = canRate;
      _loading = false;
    });
  }

  Future<void> _openRateVolunteerDialog(
    ParticipantRatingSummary participant,
  ) async {
    final settings = widget.settings;
    int selectedScore = 5;
    final feedbackController = TextEditingController();
    bool submitting = false;
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            settings.t('Rate Volunteer', 'Calificar Voluntario'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.volunteerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (participant.volunteerUsername != null)
                  Text(
                    '@${participant.volunteerUsername}',
                    style: const TextStyle(fontSize: 12),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (idx) {
                    final star = idx + 1;
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 34),
                      icon: Icon(
                        star <= selectedScore
                            ? CupertinoIcons.star_fill
                            : CupertinoIcons.star,
                        color: BvColors.orange,
                        size: 25,
                      ),
                      onPressed: submitting
                          ? null
                          : () => setDialogState(() => selectedScore = star),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: feedbackController,
                  maxLines: 3,
                  enabled: !submitting,
                  decoration: InputDecoration(
                    labelText: settings.t(
                      'Comment (optional)',
                      'Comentario (opcional)',
                    ),
                  ),
                ),
                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    err!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.of(ctx).pop(),
              child: Text(settings.t('Cancel', 'Cancelar')),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      setDialogState(() {
                        submitting = true;
                        err = null;
                      });
                      try {
                        await getIt<EvaluacionApi>().reviewVolunteer(
                          volunteerId: participant.volunteerId,
                          score: selectedScore,
                          feedback: feedbackController.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        await _loadData();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              settings.t(
                                'Participant rated successfully.',
                                'Calificación enviada.',
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        setDialogState(() {
                          submitting = false;
                          err = e.toString().replaceFirst('Exception: ', '');
                        });
                      }
                    },
              child: Text(settings.t('Submit', 'Enviar')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = widget.settings;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    final avgOrgScore = _orgReviews.isEmpty
        ? null
        : _orgReviews.map((r) => r.score).reduce((a, b) => a + b) /
            _orgReviews.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.building_2_fill,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _orgProfile?.organizationName.isNotEmpty == true
                          ? _orgProfile!.organizationName
                          : settings.t(
                              'Host NGO #${widget.organizationId}',
                              'ONG Anfitriona #${widget.organizationId}',
                            ),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  if (avgOrgScore != null) ...[
                    const Icon(
                      CupertinoIcons.star_fill,
                      size: 13,
                      color: BvColors.orange,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${avgOrgScore.toStringAsFixed(1)} (${_orgReviews.length})',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
              if (_orgProfile != null) ...[
                const SizedBox(height: 6),
                if (_orgProfile!.district.isNotEmpty ||
                    _orgProfile!.ruc.isNotEmpty)
                  Text(
                    [
                      if (_orgProfile!.district.isNotEmpty)
                        _orgProfile!.district,
                      if (_orgProfile!.ruc.isNotEmpty)
                        'RUC: ${_orgProfile!.ruc}',
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (_orgProfile!.phoneNumber.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Tel: ${_orgProfile!.phoneNumber}',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (_orgProfile!.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _orgProfile!.description,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 10),
              if (!widget.isOrganization || _isOwnProject) ...[
                Text(
                  settings.t(
                    'Student Reviews (${_orgReviews.length})',
                    'Calificaciones de estudiantes (${_orgReviews.length})',
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                if (_orgReviews.isEmpty)
                  Text(
                    settings.t(
                      'No student reviews yet.',
                      'Aún no tiene calificaciones de estudiantes.',
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  ..._orgReviews.take(5).map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.displayAuthor,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    CupertinoIcons.star_fill,
                                    size: 12,
                                    color: BvColors.orange,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${r.score}/5',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              if (r.evaluadorUsername != null &&
                                  r.evaluadorUsername!.isNotEmpty)
                                Text(
                                  '@${r.evaluadorUsername} · ${r.fecha}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                Text(
                                  r.fecha,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              if (r.feedback != null && r.feedback!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    r.feedback!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
              ] else
                Text(
                  settings.t(
                    'Reviews and participant lists are only shown for your own NGO projects.',
                    'Los comentarios y participantes solo se muestran en proyectos propios de tu ONG.',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (widget.isOrganization && _isOwnProject) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.t(
                    'Accepted Participants & Ratings (${_participants.length})',
                    'Participantes y Calificaciones (${_participants.length})',
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                if (_participants.isEmpty)
                  Text(
                    settings.t(
                      'No accepted participants yet.',
                      'Aún no hay participantes aceptados.',
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  ..._participants.map((p) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.volunteerName,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    if (p.volunteerUsername != null &&
                                        p.volunteerUsername!.isNotEmpty)
                                      Text(
                                        '@${p.volunteerUsername}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Icon(
                                CupertinoIcons.star_fill,
                                size: 13,
                                color: BvColors.orange,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                p.totalReviews > 0
                                    ? '${p.averageScore.toStringAsFixed(1)} (${p.totalReviews})'
                                    : settings.t('Unrated', 'Sin calif.'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          if (p.reviews.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            ...p.reviews.take(2).map(
                                  (rev) => Text(
                                    '• ${rev.displayAuthor}: ${rev.score}/5'
                                    '${rev.feedback != null ? ' — ${rev.feedback}' : ''}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                          ],
                          if (_canRateParticipants) ...[
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _openRateVolunteerDialog(p),
                                child: Text(
                                  settings.t(
                                    'Rate Volunteer',
                                    'Calificar participante',
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
