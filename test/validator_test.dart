import 'package:test/test.dart';
import 'package:mini_app_metadata/generator/validator.dart';
import 'package:mini_app_metadata/models/mini_app_config.dart';

void main() {
  group('ConfigValidator', () {
    test('detects duplicate ids and invalid fields', () {
      final configs = <MiniAppConfig>[
        MiniAppConfig(
            id: 'payment',
            displayName: 'Payment',
            entrypoint: 'payment',
            library: 'package:payment_app/entry.dart'),
        MiniAppConfig(
            id: 'payment',
            displayName: 'Dup',
            entrypoint: 'payment',
            library: 'package:payment_app/entry.dart'),
      ];

      final validator = ConfigValidator();
      final result = validator.validateConfigs(configs);
      expect(result.isValid, isFalse);
      expect(result.errors.any((e) => e.contains('Duplicate ID')), isTrue);
    });
  });
}
