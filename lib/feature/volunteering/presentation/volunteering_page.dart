import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/location_service.dart';
import 'package:block_voluntariado/core/peru_districts.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class VolunteeringPage extends StatefulWidget {
  final VoidCallback? onOpportunityPublished;

  const VolunteeringPage({super.key, this.onOpportunityPublished});

  @override
  State<VolunteeringPage> createState() => _VolunteeringPageState();
}

class _VolunteeringPageState extends State<VolunteeringPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  String _district = 'Santiago de Surco';
  final _vacanciesController = TextEditingController(text: '20');
  String _cause = 'Medio Ambiente';
  DateTime _startDate = DateTime.now().add(const Duration(days: 7));
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 13, minute: 0);
  double? _lat;
  double? _lon;
  String? _geocodeNotice;
  bool _isGeocoding = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _vacanciesController.dispose();
    super.dispose();
  }

  Future<void> _geocodeAddress(AppSettings settings) async {
    final query = _addressController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isGeocoding = true;
      _geocodeNotice = null;
    });

    try {
      final place = await getIt<NominatimGeocoder>().geocodeAddress(query);
      if (!mounted) return;
      if (place != null) {
        setState(() {
          _lat = place.latitude;
          _lon = place.longitude;
          _geocodeNotice =
              'OpenStreetMap: ${place.latitude.toStringAsFixed(4)}, ${place.longitude.toStringAsFixed(4)}';
        });
      } else {
        setState(() {
          _geocodeNotice = settings.t(
            'Coordinates not found; default Lima pin will be used.',
            'No se encontraron coordenadas; se usará pin Lima.',
          );
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _geocodeNotice = settings.t(
          'Unable to reach Nominatim geocoding.',
          'No se pudo consultar Nominatim.',
        );
      });
    } finally {
      if (mounted) setState(() => _isGeocoding = false);
    }
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> _submitForm(AppSettings settings) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(
            settings.t(
              'End date cannot be earlier than start date.',
              'La fecha de fin no puede ser anterior a la de inicio.',
            ),
          ),
        ),
      );
      return;
    }

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (_formatDate(_startDate) == _formatDate(_endDate) &&
        endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(
            settings.t(
              'End time must be after start time.',
              'La hora de fin debe ser posterior a la hora de inicio.',
            ),
          ),
        ),
      );
      return;
    }

    final session = getIt<SessionManager>().current;
    if (session == null || !session.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settings.t(
              'You must sign in before publishing an opportunity.',
              'Debes iniciar sesión para publicar un voluntariado.',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final orgId = session.userId;
    final vacancies = int.tryParse(_vacanciesController.text.trim()) ?? 20;

    try {
      await getIt<Volunteeringrepository>().createVolunteering(
        organizationId: orgId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        causeType: _cause,
        totalVacancies: vacancies < 1 ? 1 : vacancies,
        startDate: _formatDate(_startDate),
        endDate: _formatDate(_endDate),
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        addressLine: _addressController.text.trim(),
        district: _district,
        latitude: _lat,
        longitude: _lon,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settings.t(
              'Opportunity published successfully.',
              'Voluntariado publicado correctamente.',
            ),
          ),
        ),
      );
      _formKey.currentState?.reset();
      _titleController.clear();
      _descriptionController.clear();
      _addressController.clear();
      setState(() {
        _lat = null;
        _lon = null;
        _geocodeNotice = null;
      });
      widget.onOpportunityPublished?.call();
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(
            raw.isNotEmpty
                ? raw
                : settings.t(
                    'Failed to publish opportunity on server.',
                    'No se pudo publicar el voluntariado en el servidor.',
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    setupDependencies();
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Create Opportunity', 'Crear Voluntariado'),
            actions: const [BvAppearanceActions()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: settings.t(
                          'Opportunity Title',
                          'Título del Voluntariado',
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? settings.t('Required field', 'Campo obligatorio')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _cause,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: settings.t('Cause', 'Causa'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Medio Ambiente',
                          child: Text(settings.t('Environment', 'Medio Ambiente')),
                        ),
                        DropdownMenuItem(
                          value: 'Educación',
                          child: Text(settings.t('Education', 'Educación')),
                        ),
                        DropdownMenuItem(
                          value: 'Comunidad',
                          child: Text(settings.t('Community', 'Comunidad')),
                        ),
                        DropdownMenuItem(
                          value: 'Salud y Bienestar',
                          child: Text(settings.t('Health & Wellness', 'Salud y Bienestar')),
                        ),
                        DropdownMenuItem(
                          value: 'Tecnología',
                          child: Text(settings.t('Technology', 'Tecnología')),
                        ),
                        DropdownMenuItem(
                          value: 'Animales',
                          child: Text(settings.t('Animals', 'Animales')),
                        ),
                        DropdownMenuItem(
                          value: 'Arte y Cultura',
                          child: Text(settings.t('Arts & Culture', 'Arte y Cultura')),
                        ),
                        DropdownMenuItem(
                          value: 'Ayuda Humanitaria',
                          child: Text(settings.t('Humanitarian Aid', 'Ayuda Humanitaria')),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _cause = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: settings.t(
                          'Detailed Description',
                          'Descripción detallada',
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? settings.t('Required field', 'Campo obligatorio')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: settings.t(
                          'Location / Address',
                          'Ubicación / Modalidad',
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? settings.t('Required field', 'Campo obligatorio')
                          : null,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed:
                          _isGeocoding ? null : () => _geocodeAddress(settings),
                      icon: _isGeocoding
                          ? const CupertinoActivityIndicator(radius: 8)
                          : const Icon(CupertinoIcons.map_pin_ellipse, size: 17),
                      label: Text(
                        settings.t(
                          'Validate address (OpenStreetMap)',
                          'Validar ubicación (OpenStreetMap)',
                        ),
                      ),
                    ),
                    if (_geocodeNotice != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _geocodeNotice!,
                        style: TextStyle(fontSize: 12, color: scheme.primary),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PeruDistrictPickerField(
                            value: _district,
                            label: settings.t('District (Peru)', 'Distrito (Perú)'),
                            searchPlaceholder: settings.t(
                              'Search Peru district...',
                              'Buscar distrito del Perú...',
                            ),
                            onChanged: (val) => setState(() => _district = val),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _vacanciesController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: settings.t('Openings', 'Vacantes'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime.now(),
                                lastDate:
                                    DateTime.now().add(const Duration(days: 730)),
                              );
                              if (picked != null) {
                                setState(() {
                                  _startDate = picked;
                                  if (_endDate.isBefore(picked)) {
                                    _endDate = picked;
                                  }
                                });
                              }
                            },
                            icon: const Icon(CupertinoIcons.calendar, size: 16),
                            label: Text(
                              '${settings.t('Start', 'Inicio')}: ${_formatDate(_startDate)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _endDate.isBefore(_startDate)
                                    ? _startDate
                                    : _endDate,
                                firstDate: _startDate,
                                lastDate:
                                    DateTime.now().add(const Duration(days: 730)),
                              );
                              if (picked != null) {
                                setState(() => _endDate = picked);
                              }
                            },
                            icon: const Icon(CupertinoIcons.calendar, size: 16),
                            label: Text(
                              '${settings.t('End', 'Fin')}: ${_formatDate(_endDate)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _startTime,
                              );
                              if (picked != null) {
                                setState(() => _startTime = picked);
                              }
                            },
                            icon: const Icon(CupertinoIcons.clock, size: 16),
                            label: Text(
                              '${settings.t('Start time', 'Hora inicio')}: ${_formatTime(_startTime)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _endTime,
                              );
                              if (picked != null) {
                                setState(() => _endTime = picked);
                              }
                            },
                            icon: const Icon(CupertinoIcons.clock, size: 16),
                            label: Text(
                              '${settings.t('End time', 'Hora fin')}: ${_formatTime(_endTime)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: BvColors.orange,
                        foregroundColor: BvColors.white,
                      ),
                      onPressed:
                          _isSubmitting ? null : () => _submitForm(settings),
                      child: _isSubmitting
                          ? const CupertinoActivityIndicator(
                              color: BvColors.white,
                            )
                          : Text(
                              settings.t(
                                'Publish Opportunity',
                                'Publicar Voluntariado',
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
