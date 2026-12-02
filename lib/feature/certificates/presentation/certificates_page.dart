import 'package:block_voluntariado/core/app_settings.dart';
import 'package:block_voluntariado/core/qr_payload_parser.dart';
import 'package:block_voluntariado/core/service_locator.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/core/theme.dart';
import 'package:block_voluntariado/core/ui_components.dart';
import 'package:block_voluntariado/feature/certificates/domain/digital_certificate.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/certificate_api.dart';
import 'package:block_voluntariado/feature/certificates/infrastructure/evaluacion_api.dart';
import 'package:block_voluntariado/feature/certificates/presentation/qr_scanner_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CertificatesPage extends StatefulWidget {
  const CertificatesPage({super.key});

  @override
  State<CertificatesPage> createState() => _CertificatesPageState();
}

class _CertificatesPageState extends State<CertificatesPage> {
  final _hashController = TextEditingController();
  bool _isLoading = true;
  bool _isVerifying = false;
  List<DigitalCertificate> _certificates = [];
  String? _loadError;
  String? _verificationResult;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _hashController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final session = getIt<SessionManager>().current;
    if (session == null || session.isOrganization || session.volunteerId == null) {
      if (!mounted) return;
      setState(() {
        _certificates = [];
        _loadError = null;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final items = await getIt<CertificateApi>().getVolunteerCertificates(
        session.volunteerId!,
      );
      if (!mounted) return;
      setState(() {
        _certificates = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyHash(AppSettings settings, String raw) async {
    final hash = QrPayloadParser.extractCertificateHash(raw);
    if (hash == null) {
      setState(() {
        _verificationResult = settings.t(
          'Enter or scan a valid SHA-256 certificate hash.',
          'Ingresa o escanea un hash SHA-256 válido.',
        );
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _hashController.text = hash;
      _verificationResult = null;
    });

    try {
      final cert = await getIt<CertificateApi>().verifyByHash(hash);
      if (!mounted) return;
      setState(() {
        _verificationResult = cert.integrityVerified
            ? settings.t(
                'Verified (${cert.accreditedHours} h) · ${cert.verificationMethod}',
                'Verificado (${cert.accreditedHours} h) · ${cert.verificationMethod}',
              )
            : settings.t(
                'Signature check failed for this hash.',
                'La verificación criptográfica falló para este hash.',
              );
      });
    } catch (_) {
      final localMatch = _certificates
          .where((c) => c.verificationHash.toLowerCase() == hash.toLowerCase())
          .firstOrNull;
      if (!mounted) return;
      setState(() {
        _verificationResult = localMatch != null
            ? settings.t(
                'Verified offline (${localMatch.accreditedHours} h) · ${localMatch.verificationMethod}',
                'Verificado en caché (${localMatch.accreditedHours} h) · ${localMatch.verificationMethod}',
              )
            : settings.t(
                'Certificate not found on registry.',
                'Certificado no encontrado en el registro.',
              );
      });
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _scanQr(AppSettings settings) async {
    final scanned = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerPage()),
    );
    if (scanned != null && mounted) {
      await _verifyHash(settings, scanned);
    }
  }

  void _showQrModal(BuildContext context, DigitalCertificate cert, AppSettings settings) {
    final scheme = Theme.of(context).colorScheme;
    final qrPayload = QrPayloadParser.buildCertificatePayload(cert.verificationHash);
    final locationParts = [
      if (cert.district != null && cert.district!.isNotEmpty) cert.district!,
      if (cert.addressLine != null && cert.addressLine!.isNotEmpty) cert.addressLine!,
    ];
    final dateRange = [
      if (cert.startDate != null && cert.startDate!.isNotEmpty) cert.startDate!,
      if (cert.endDate != null &&
          cert.endDate!.isNotEmpty &&
          cert.endDate != cert.startDate)
        cert.endDate!,
    ].join(' - ');
    final timeRange = [
      if (cert.startTime != null && cert.startTime!.isNotEmpty) cert.startTime!,
      if (cert.endTime != null && cert.endTime!.isNotEmpty) cert.endTime!,
    ].join(' - ');
    final scheduleParts = [
      if (dateRange.isNotEmpty) dateRange,
      if (timeRange.isNotEmpty) timeRange,
    ];

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.t(
                      'Official Volunteering Diploma',
                      'Diploma Oficial de Voluntariado',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cert.convocatoriaTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (cert.volunteerName != null) ...[
                    Text(
                      '${settings.t('Awarded to', 'Otorgado a')}: ${cert.volunteerName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    '${settings.t('Organization', 'Organización')}: ${cert.organizationName}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (locationParts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${settings.t('Location', 'Lugar')}: ${locationParts.join(' · ')}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (scheduleParts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${settings.t('Schedule', 'Jornada')}: ${scheduleParts.join(' · ')}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${cert.accreditedHours} ${settings.t('accredited hours', 'horas acreditadas')} · ${settings.t('Issued', 'Emisión')}: ${cert.issuedAt}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: SizedBox(
                      width: 168,
                      height: 168,
                      child: QrImageView(
                        data: qrPayload,
                        version: QrVersions.auto,
                        size: 168,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cert.verificationMethod,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: BvColors.success,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cert.verificationHash,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontFamily: 'Courier',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: cert.verificationHash),
                          );
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                settings.t(
                                  'Hash copied to clipboard.',
                                  'Hash copiado.',
                                ),
                              ),
                            ),
                          );
                        },
                        child: Text(settings.t('Copy Hash', 'Copiar Hash')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(settings.t('Close', 'Cerrar')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = getIt<AppSettings>();
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isOrganization =
            getIt<SessionManager>().current?.isOrganization ?? false;

        return Scaffold(
          appBar: BvIosHeader(
            title: settings.t('Certificates', 'Certificados'),
            actions: [
              if (!isOrganization)
                BvRefreshAction(onRefresh: _load, isLoading: _isLoading),
              const BvAppearanceActions(),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          settings.t(
                            'Certificate Verifier (SHA-256 + HMAC)',
                            'Verificador de Certificados (SHA-256 + HMAC)',
                          ),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _hashController,
                          decoration: InputDecoration(
                            hintText: settings.t(
                              'Paste hash or scan QR code',
                              'Pegar hash o escanear código QR',
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _scanQr(settings),
                                icon: const Icon(CupertinoIcons.qrcode_viewfinder, size: 18),
                                label: Text(settings.t('Scan QR', 'Escanear QR')),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: _isVerifying
                                    ? null
                                    : () => _verifyHash(
                                          settings,
                                          _hashController.text,
                                        ),
                                child: _isVerifying
                                    ? const CupertinoActivityIndicator(
                                        color: Colors.white,
                                      )
                                    : Text(settings.t('Verify', 'Verificar')),
                              ),
                            ),
                          ],
                        ),
                        if (_verificationResult != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _verificationResult!,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isOrganization) ...[
                    const SizedBox(height: 16),
                    Text(
                      settings.t('Issued Certificates', 'Certificados Emitidos'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CupertinoActivityIndicator(),
                        ),
                      )
                    else if (_loadError != null && _certificates.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _loadError!,
                          style: TextStyle(color: scheme.error),
                        ),
                      )
                    else if (_certificates.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          settings.t(
                            'No certificates issued yet.',
                            'Aún no tienes certificados emitidos.',
                          ),
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      )
                    else
                      BvInsetGroup(
                        children: _certificates.map((cert) {
                          return Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      CupertinoIcons.checkmark_seal_fill,
                                      size: 18,
                                      color: cert.integrityVerified
                                          ? BvColors.success
                                          : scheme.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        cert.convocatoriaTitle,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${cert.accreditedHours} h',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${cert.organizationName} · ${cert.issuedAt}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CupertinoButton(
                                      padding: EdgeInsets.zero,
                                      minSize: 28,
                                      onPressed: () => _showRateNgoDialog(
                                        context,
                                        cert,
                                        settings,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            CupertinoIcons.star_fill,
                                            size: 14,
                                            color: BvColors.orange,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            settings.t(
                                              'Rate NGO',
                                              'Evaluar ONG',
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: BvColors.orange,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    CupertinoButton(
                                      padding: EdgeInsets.zero,
                                      minSize: 28,
                                      onPressed: () =>
                                          _showQrModal(context, cert, settings),
                                      child: Text(
                                        settings.t(
                                          'View Diploma & QR',
                                          'Ver Diploma y QR',
                                        ),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showRateNgoDialog(
    BuildContext context,
    DigitalCertificate cert,
    AppSettings settings,
  ) async {
    int selectedScore = 5;
    final feedbackController = TextEditingController();
    bool isSubmitting = false;
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            settings.t('Rate Organization', 'Calificar a la ONG'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cert.organizationName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 36),
                      icon: Icon(
                        star <= selectedScore
                            ? CupertinoIcons.star_fill
                            : CupertinoIcons.star,
                        color: BvColors.orange,
                        size: 26,
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () => setDialogState(() => selectedScore = star),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: feedbackController,
                  maxLines: 3,
                  enabled: !isSubmitting,
                  decoration: InputDecoration(
                    labelText: settings.t(
                      'Comment (optional)',
                      'Comentario (opcional)',
                    ),
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorText!,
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
              onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
              child: Text(settings.t('Cancel', 'Cancelar')),
            ),
            FilledButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setDialogState(() {
                        isSubmitting = true;
                        errorText = null;
                      });
                      try {
                        await getIt<EvaluacionApi>().reviewOrganization(
                          organizationId:
                              cert.organizationId ?? cert.convocatoriaId,
                          score: selectedScore,
                          feedback: feedbackController.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              settings.t(
                                'Rating submitted successfully.',
                                'Calificación enviada correctamente.',
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        setDialogState(() {
                          isSubmitting = false;
                          errorText =
                              e.toString().replaceFirst('Exception: ', '');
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
}
