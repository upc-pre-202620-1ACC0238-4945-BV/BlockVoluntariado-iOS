class QrPayloadParser {
  static const String _certPrefix = 'BV-CERT:';
  static const String _activityPrefix = 'BV-ACT:';
  static final RegExp _hex64Regex = RegExp(r'^[a-fA-F0-9]{64}$');

  static String buildCertificatePayload(String verificationHash) =>
      '$_certPrefix$verificationHash';

  static String buildActivityPayload(int activityId) =>
      '$_activityPrefix$activityId';

  static String? extractCertificateHash(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.toUpperCase().startsWith(_certPrefix)) {
      final hash = trimmed.substring(_certPrefix.length).trim();
      return hash.isEmpty ? null : hash;
    }

    const token = '/verificar/';
    final idx = trimmed.indexOf(token);
    if (idx >= 0) {
      final extracted =
          trimmed.substring(idx + token.length).split('?').first.trim();
      return extracted.isEmpty ? null : extracted;
    }

    if (_hex64Regex.hasMatch(trimmed)) {
      return trimmed;
    }

    if (trimmed.length >= 8 &&
        !trimmed.toUpperCase().startsWith(_activityPrefix)) {
      return trimmed;
    }
    return null;
  }

  static int? extractActivityId(String rawValue) {
    final trimmed = rawValue.trim();
    if (!trimmed.toUpperCase().startsWith(_activityPrefix)) return null;
    return int.tryParse(trimmed.substring(_activityPrefix.length).trim());
  }
}
