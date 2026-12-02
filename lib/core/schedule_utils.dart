int calculateScheduleHours({
  String? startDate,
  String? endDate,
  String? startTime,
  String? endTime,
}) {
  final startMinutes = _parseTimeMinutes(startTime);
  final endMinutes = _parseTimeMinutes(endTime);
  if (startMinutes == null || endMinutes == null || endMinutes <= startMinutes) {
    return 4;
  }

  final dailyMinutes = endMinutes - startMinutes;
  int days = 1;
  final sDate = _parseDate(startDate);
  final eDate = _parseDate(endDate);
  if (sDate != null && eDate != null && !eDate.isBefore(sDate)) {
    days = eDate.difference(sDate).inDays + 1;
  }

  final computed = ((dailyMinutes * days) / 60.0).round();
  return computed < 1 ? 1 : computed;
}

int? _parseTimeMinutes(String? raw) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.isEmpty) return null;
  final parts = trimmed.split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0].trim());
  final m = int.tryParse(parts[1].trim());
  if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
    return null;
  }
  return h * 60 + m;
}

DateTime? _parseDate(String? raw) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.length < 10) return null;
  return DateTime.tryParse(trimmed.substring(0, 10));
}
