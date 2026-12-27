enum UnitCategory {
  temperature('Temperature', ['°C', '°F']),
  length('Length', ['m', 'ft', 'cm']),
  weight('Weight', ['kg', 'lb']);

  const UnitCategory(this.label, this.units);
  final String label;
  final List<String> units;
}

abstract final class UnitConverter {
  static String? validate(String? text, UnitCategory category) {
    final value = double.tryParse(text?.trim() ?? '');
    if (text == null || text.trim().isEmpty) return 'Enter a value.';
    if (value == null || !value.isFinite) return 'Enter a finite number.';
    if (category != UnitCategory.temperature && value <= 0) {
      return 'Enter a value greater than zero.';
    }
    return null;
  }

  static double convert(
    UnitCategory category,
    double value,
    String from,
    String to,
  ) {
    if (!category.units.contains(from) || !category.units.contains(to)) {
      throw ArgumentError('Units must belong to the selected category.');
    }
    if (!value.isFinite ||
        (category != UnitCategory.temperature && value <= 0)) {
      throw ArgumentError('Invalid input value.');
    }
    if (from == to) return value;
    if (category == UnitCategory.temperature) {
      return from == '°C' ? value * 9 / 5 + 32 : (value - 32) * 5 / 9;
    }
    final factors = category == UnitCategory.length
        ? {'m': 1.0, 'ft': 0.3048, 'cm': 0.01}
        : {'kg': 1.0, 'lb': 0.45359237};
    return value * factors[from]! / factors[to]!;
  }
}
