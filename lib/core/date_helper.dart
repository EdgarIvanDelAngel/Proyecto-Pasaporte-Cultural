/// Proveedor de fecha/hora actual inyectable para consistencia y pruebas deterministas.
typedef Clock = DateTime Function();

/// Utilidades comunes de manejo de fechas y criterio de día calendario.
///
/// **Criterio de día y zona horaria:**
/// Todas las comparaciones de día (límite de 1 visita por lugar al día y vigencia
/// inclusiva de retos) se evalúan en **fecha calendario local** del dispositivo
/// (`dateTime.toLocal()` normalizado a año-mes-día `00:00:00`).
class DateHelper {
  DateHelper._();

  static const List<String> _monthNames = <String>[
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  /// Normaliza una fecha/hora a su fecha calendario local (00:00:00).
  static DateTime normalizeLocalDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Determina si dos instantes corresponden al mismo día calendario local.
  static bool isSameLocalDay(DateTime a, DateTime b) {
    final dayA = normalizeLocalDate(a);
    final dayB = normalizeLocalDate(b);
    return dayA.year == dayB.year &&
        dayA.month == dayB.month &&
        dayA.day == dayB.day;
  }

  /// Verifica si [target] está dentro del rango `[startDate, endDate]` inclusive,
  /// comparando por día calendario local.
  static bool isWithinInclusiveRange(
    DateTime target,
    DateTime startDate,
    DateTime endDate,
  ) {
    final day = normalizeLocalDate(target);
    final start = normalizeLocalDate(startDate);
    final end = normalizeLocalDate(endDate);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Devuelve la clave de mes `YYYY-MM` en horario local.
  static String monthKey(DateTime dateTime) {
    final local = dateTime.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    return '${local.year}-$month';
  }

  /// Formatea una clave de mes `YYYY-MM` en etiqueta legible (ej. `Noviembre 2026`).
  static String formatMonthKey(String key) {
    final parts = key.split('-');
    if (parts.length != 2) return key;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return key;
    return '${_monthNames[month - 1]} $year';
  }

  /// Formatea una fecha como `DD/MM/YYYY`.
  static String formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  /// Formatea fecha y hora como `DD/MM/YYYY HH:mm`.
  static String formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${formatDate(local)} $hour:$minute';
  }
}
