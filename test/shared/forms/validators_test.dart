import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/l10n/gen/app_localizations_en.dart';
import 'package:mobile_flutter_core/shared/forms/validators.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('required', () {
    final v = Validators.required(l10n);
    expect(v(null), l10n.validationRequired);
    expect(v('   '), l10n.validationRequired);
    expect(v('a'), isNull);
  });

  test('email ignores empty value (combine with required)', () {
    final v = Validators.email(l10n);
    expect(v(''), isNull);
    expect(v('a@b.co'), isNull);
    expect(v('not-an-email'), l10n.validationEmail);
  });

  test('minLength', () {
    final v = Validators.minLength(l10n, 8);
    expect(v('short'), l10n.validationMinLength(8));
    expect(v('long enough'), isNull);
  });

  test('numbers', () {
    expect(Validators.positiveNumber(l10n)('0'), isNotNull);
    expect(Validators.positiveNumber(l10n)('9.99'), isNull);
    expect(Validators.nonNegativeInt(l10n)('-1'), isNotNull);
    expect(Validators.nonNegativeInt(l10n)('1.5'), isNotNull);
    expect(Validators.nonNegativeInt(l10n)('0'), isNull);
  });

  test('compose returns the first error', () {
    final v = Validators.compose([
      Validators.required(l10n),
      Validators.email(l10n),
    ]);
    expect(v(''), l10n.validationRequired);
    expect(v('x'), l10n.validationEmail);
  });

  test('matches', () {
    final v = Validators.matches(l10n, () => 'secret');
    expect(v('secret'), isNull);
    expect(v('other'), l10n.validationPasswordMismatch);
  });
}
