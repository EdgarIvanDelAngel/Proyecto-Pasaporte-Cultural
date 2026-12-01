import 'date_helper.dart';

/// Validadores puros reutilizables en servicios y formularios.
class Validators {
  Validators._();

  /// Valida que un texto obligatorio no esté vacío y cumpla con longitud mínima.
  static String? requiredText(
    String? value, {
    required String fieldLabel,
    int minLength = 2,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldLabel es obligatorio.';
    }
    if (trimmed.length < minLength) {
      return '$fieldLabel debe tener al menos $minLength caracteres.';
    }
    return null;
  }

  /// Normaliza un código de registro de lugar (sin espacios externos y en mayúsculas).
  static String normalizeCode(String rawCode) => rawCode.trim().toUpperCase();

  /// Valida formato básico de un código de registro cultural (ej. `MUS-001`).
  static String? registrationCode(String? value) {
    final normalized = normalizeCode(value ?? '');
    if (normalized.isEmpty) {
      return 'El código de registro es obligatorio.';
    }
    if (normalized.length < 4) {
      return 'El código debe tener al menos 4 caracteres.';
    }
    final validPattern = RegExp(r'^[A-Z0-9\-_]+$');
    if (!validPattern.hasMatch(normalized)) {
      return 'Usa solo letras, números, guiones o guiones bajos.';
    }
    return null;
  }

  /// Valida que la meta de un reto sea un entero mayor que cero.
  static String? positiveGoal(int? value) {
    if (value == null || value <= 0) {
      return 'La meta debe ser un número entero mayor que cero.';
    }
    return null;
  }

  /// Valida que la fecha inicial no sea posterior a la fecha final.
  static String? dateRange(DateTime startDate, DateTime endDate) {
    final start = DateHelper.normalizeLocalDate(startDate);
    final end = DateHelper.normalizeLocalDate(endDate);
    if (start.isAfter(end)) {
      return 'La fecha inicial no puede ser posterior a la fecha final.';
    }
    return null;
  }
}
