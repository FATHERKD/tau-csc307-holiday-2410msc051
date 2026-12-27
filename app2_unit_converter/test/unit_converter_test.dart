import 'package:app2_unit_converter/logic/unit_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('temperature conversion supports freezing and negative values', () {
    expect(UnitConverter.convert(UnitCategory.temperature, 0, '°C', '°F'), 32);
    expect(
      UnitConverter.convert(UnitCategory.temperature, 212, '°F', '°C'),
      100,
    );
    expect(
      UnitConverter.convert(UnitCategory.temperature, -40, '°C', '°F'),
      -40,
    );
  });
  test('all length and weight pairs round trip using standard factors', () {
    for (final category in [UnitCategory.length, UnitCategory.weight]) {
      for (final from in category.units) {
        for (final to in category.units) {
          final value = UnitConverter.convert(category, 12.5, from, to);
          expect(
            UnitConverter.convert(category, value, to, from),
            closeTo(12.5, 1e-9),
          );
        }
      }
    }
    expect(
      UnitConverter.convert(UnitCategory.length, 1, 'ft', 'cm'),
      closeTo(30.48, 1e-9),
    );
    expect(
      UnitConverter.convert(UnitCategory.weight, 1, 'lb', 'kg'),
      0.45359237,
    );
  });
  test('validation rejects empty, nonfinite and nonnumeric inputs', () {
    for (final value in ['', 'abc', 'NaN', 'Infinity', '1e999']) {
      expect(
        UnitConverter.validate(value, UnitCategory.temperature),
        isNotNull,
      );
    }
    for (final value in ['0', '-1']) {
      expect(UnitConverter.validate(value, UnitCategory.length), isNotNull);
      expect(UnitConverter.validate(value, UnitCategory.weight), isNotNull);
      expect(UnitConverter.validate(value, UnitCategory.temperature), isNull);
    }
    expect(
      () => UnitConverter.convert(UnitCategory.length, 1, 'm', 'kg'),
      throwsArgumentError,
    );
  });
}
